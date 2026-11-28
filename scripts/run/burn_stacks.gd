class_name BurnStacks
extends RefCounted
## Uncapped, independently expiring damage-over-time stacks (design doc §5.1).
##
## Every propellant unit that hits an enemy adds one stack. Each stack keeps
## its own expiry time and damage value. Units fired in the same frame share
## an expiry, so they are stored as one entry with a count - numerically
## identical to storing them separately, but cheap with thousands of stacks.
## Entries are kept sorted by expiry so pruning only looks at the front.

var _expiry := PackedFloat64Array()
var _damage := PackedFloat32Array()     # total damage per tick for the entry
var _count := PackedInt32Array()
var _born := PackedFloat64Array()       # when the entry was applied (aging fuels)
var _flags := PackedByteArray()         # v0.9.4: reactions already applied to the entry (FLAG_*)
## LAB (dmg0966): who put each entry there. A caller names it in `src` just before it adds stacks; it is the
## gun again after every add. Kept for every run (a byte an entry); only the lab reads it.
var _src := PackedByteArray()
const MERGE_DT := 0.1                 # v0.9.70: lots this close in expiry and birth are kept as one
var mixed := false                    # v0.9.69: true once anything but the gun has placed a stack here (until it empties)
const SRC := ["gun", "gear", "spread", "set", "exotic", "reaction"]
const SRC_GUN := 0
const SRC_GEAR := 1                     # vents, bursts, pools, blasts' stacks, chains: what parts and keystones add
const SRC_SPREAD := 2                   # stacks copied onto neighbours by a part's Spreading
const SRC_SET := 3
const SRC_EXOTIC := 4
const SRC_REACTION := 5                 # Spatter, Inferno, Isotope arc
static var src := 0
const FLAG_BURNOFF := 1
const FLAG_TAR := 2
const FLAG_PASSED := 4                  # v0.9.39: a stack Potluck's Patient Zero shared (it isn't shared again)
const FLAG_CONTAGION := 8               # LAB (archetypes): Spreader's Contagion second-generation hop (stops at gen 2)
var _head := 0
var damage_sum := 0.0                   # sum over live stacks
var stack_count := 0                    # live stacks


func add(damage_per_stack: float, stacks: int, expires_at: float, born := -1.0, flags := 0) -> void:
	var dmg := damage_per_stack * stacks
	var who := src
	src = SRC_GUN
	if who != SRC_GUN:
		mixed = true
	if born < 0.0:
		born = expires_at
	var n := _expiry.size()
	# v0.9.70: a lot that would sit within MERGE_DT of a like one (same placer, same flags, born together) joins it.
	# Without this a set that passes stacks on (Potluck) copied every lot onto every neighbour every second: one
	# mutant carried tens of thousands of lots and a fight crawled (night0970).
	if n > _head:
		var j := n - 1 if expires_at >= _expiry[n - 1] else maxi(_expiry.bsearch(expires_at, true), _head)
		for c in [j, j - 1]:
			if c >= _head and c < n and absf(_expiry[c] - expires_at) < MERGE_DT and _flags[c] == flags and _src[c] == who and absf(_born[c] - born) < MERGE_DT:
				_damage[c] += dmg
				_count[c] += stacks
				damage_sum += dmg
				stack_count += stacks
				return
	if n == _head or expires_at >= _expiry[n - 1]:
		_expiry.append(expires_at)
		_damage.append(dmg)
		_count.append(stacks)
		_born.append(born)
		_flags.append(flags)
		_src.append(who)
	else:
		var i := maxi(_expiry.bsearch(expires_at, true), _head)
		_expiry.insert(i, expires_at)
		_damage.insert(i, dmg)
		_count.insert(i, stacks)
		_born.insert(i, born)
		_flags.insert(i, flags)
		_src.insert(i, who)
	damage_sum += dmg
	stack_count += stacks


## Drop every stack whose expiry is at or before `now`.
func prune(now: float) -> void:
	var n := _expiry.size()
	while _head < n and _expiry[_head] <= now:
		damage_sum -= _damage[_head]
		stack_count -= _count[_head]
		_head += 1
	if _head >= n:
		_expiry.clear()
		_damage.clear()
		_count.clear()
		_born.clear()
		_flags.clear()
		_src.clear()
		mixed = false
		_head = 0
		damage_sum = 0.0
		stack_count = 0
	elif _head > 64 and _head * 2 > n:
		_expiry = _expiry.slice(_head)
		_damage = _damage.slice(_head)
		_count = _count.slice(_head)
		_born = _born.slice(_head)
		_flags = _flags.slice(_head)
		_src = _src.slice(_head)
		_head = 0


func clear() -> void:
	prune(INF)


## LAB (archetypes): Napalm clings. Prune, but when every stack has run out one stays, with `burn` seconds more.
func prune_cling(now: float, burn: float) -> void:
	var n := _expiry.size()
	if n <= _head or _expiry[n - 1] > now:
		prune(now)
		return
	var per := _damage[n - 1] / maxf(1.0, float(_count[n - 1]))
	var born := _born[n - 1]
	var flags := int(_flags[n - 1])
	var who := int(_src[n - 1])
	prune(now)
	src = who
	add(per, 1, now + burn, born, flags)


## LAB (exotics0940): every live stack burns for `burn` seconds from now (Never dries).
func refresh(now: float, burn: float) -> void:
	for i in range(_head, _expiry.size()):
		if _expiry[i] > now:
			_expiry[i] = now + burn


## LAB (exotics0940): every live stack is `dt` seconds older (Afterglow).
func age_all(dt: float) -> void:
	for i in range(_head, _born.size()):
		_born[i] -= dt


## LAB (exotics0940): prune, but `share` of the stacks that ran out start their burn again, as old as they
## were (Half-life). Returns how many stayed.
func prune_keep(now: float, burn: float, share: float) -> int:
	var keep := []
	var acc := 0.0
	var n := _expiry.size()
	var i := _head
	while i < n and _expiry[i] <= now:
		acc += _count[i] * share
		var k := int(floor(acc + 0.0001))
		if k > 0:
			acc -= k
			keep.append([_damage[i] / maxf(1.0, float(_count[i])), k, _born[i], _flags[i], _src[i]])
		i += 1
	prune(now)
	var total := 0
	for lot in keep:
		src = int(lot[4])
		add(float(lot[0]), int(lot[1]), now + burn, float(lot[2]), int(lot[3]))
		total += int(lot[1])
	return total


## LAB (dmg0966): the live stacks' damage a tick, by who put them there (indexed like SRC).
func src_split() -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(SRC.size())
	for i in range(_head, _damage.size()):
		out[_src[i]] += _damage[i]
	return out


## Damage per tick when every stack deals `rate` more for each second it has
## burned, up to `cap` (Rad Syrup). Equals damage_sum when rate is 0.
func aged_damage(now: float, rate: float, cap: float, offset := 0.0) -> float:
	if rate <= 0.0:
		return damage_sum
	var total := 0.0
	for i in range(_head, _expiry.size()):
		if _expiry[i] <= now:
			continue
		total += _damage[i] * (1.0 + minf(cap, rate * maxf(0.0, now - _born[i] + offset)))
	return total


## LAB (archetypes, the Slow Burn): seconds the oldest live stack has burned (0 with none).
func oldest_age(now: float) -> float:
	var a := 0.0
	for i in range(_head, _expiry.size()):
		if _expiry[i] > now:
			a = maxf(a, now - _born[i])
	return a


## About `share` of the live stacks, taken evenly across expiry times, as
## [seconds_left, damage_per_stack, count] lots. Spreading copies these to
## neighbours, so the copies keep the time they had left instead of starting
## a fresh burn.
func sample(share: float, now: float, skip_flags := 0) -> Array:
	var out := []
	var acc := 0.0
	for i in range(_head, _expiry.size()):
		if _expiry[i] <= now or (skip_flags != 0 and (_flags[i] & skip_flags) != 0):
			continue
		acc += _count[i] * share
		var n := int(floor(acc + 0.0001))
		if n > 0:
			acc -= n
			out.append([_expiry[i] - now, _damage[i] / maxf(1.0, float(_count[i])), n, _flags[i]])
	if out.is_empty() and stack_count > 0 and share > 0.0 and skip_flags == 0:
		var last := _expiry.size() - 1           # always pass on at least one stack
		out.append([_expiry[last] - now, _damage[last] / maxf(1.0, float(_count[last])), 1, _flags[last]])
	return out


## Raw damage these stacks will still deal between `now` and `until`
## (used by the balance lab's bot to tell when a mutant is already done for).
func pending_damage(now: float, until: float) -> float:
	var total := 0.0
	for i in range(_head, _expiry.size()):
		var left := minf(_expiry[i], until) - now
		if left > 0.0:
			total += _damage[i] * floorf(left / Balance.TICK_INTERVAL)
	return total


## v0.9.4 (fuel reactions): what every live stack will still deal from `now` until it expires.
func remaining_damage(now: float) -> float:
	return pending_damage(now, INF)


## v0.9.4 (Burn-off): every live stack not burned off before: its time left times `time_mult`
## and its damage times `dmg_mult`, once. (Stacks already burned off keep their times, so the
## entries are re-sorted by expiry.)
func rescale(now: float, time_mult: float, dmg_mult: float) -> void:
	_apply_once(now, FLAG_BURNOFF, time_mult, 0.0, dmg_mult)


## v0.9.4 (Tar): every live stack not tarred before lasts `seconds` longer, once.
func extend(now: float, seconds: float) -> void:
	_apply_once(now, FLAG_TAR, 1.0, seconds, 1.0)


func _apply_once(now: float, flag: int, time_mult: float, add_s: float, dmg_mult: float) -> void:
	var changed := false
	for i in range(_head, _expiry.size()):
		if _expiry[i] > now and (_flags[i] & flag) == 0:
			_expiry[i] = now + (_expiry[i] - now) * time_mult + add_s
			_damage[i] *= dmg_mult
			_flags[i] = _flags[i] | flag
			changed = true
	if not changed:
		return
	# keep the entries sorted by expiry (prune() reads them from the front)
	var idx := range(_head, _expiry.size())
	idx.sort_custom(func(a, b): return _expiry[a] < _expiry[b])
	var e2 := PackedFloat64Array()
	var d2 := PackedFloat32Array()
	var c2 := PackedInt32Array()
	var b2 := PackedFloat64Array()
	var f2 := PackedByteArray()
	var s2 := PackedByteArray()
	damage_sum = 0.0
	for i in idx:
		e2.append(_expiry[i])
		d2.append(_damage[i])
		c2.append(_count[i])
		b2.append(_born[i])
		f2.append(_flags[i])
		s2.append(_src[i])
		damage_sum += _damage[i]
	_expiry = e2
	_damage = d2
	_count = c2
	_born = b2
	_flags = f2
	_src = s2
	_head = 0


## LAB (Two fuels: Marrow, Weld, Never Dries): hold live stacks from expiring before `floor_exp` (preserves sort order).
func hold_floor(now: float, floor_exp: float) -> void:
	for i in range(_head, _expiry.size()):
		if _expiry[i] <= now:
			continue
		if _expiry[i] >= floor_exp:
			break
		_expiry[i] = floor_exp


## True if any live lot carries `flag` (e.g. FLAG_PASSED for Spreader's Contagion).
func has_flag(now: float, flag: int) -> bool:
	for i in range(_head, _expiry.size()):
		if _expiry[i] > now and (_flags[i] & flag) != 0:
			return true
	return false


## v0.9.4 (Isotope arc): like sample(), with each lot's age kept: [seconds_left, damage_per_stack,
## count, seconds_burned].
func sample_aged(share: float, now: float) -> Array:
	var out := []
	var acc := 0.0
	for i in range(_head, _expiry.size()):
		if _expiry[i] <= now:
			continue
		acc += _count[i] * share
		var n := int(floor(acc + 0.0001))
		if n > 0:
			acc -= n
			out.append([_expiry[i] - now, _damage[i] / maxf(1.0, float(_count[i])), n, maxf(0.0, now - _born[i]), _flags[i]])
	return out
