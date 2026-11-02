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
var _head := 0
var damage_sum := 0.0                   # sum over live stacks
var stack_count := 0                    # live stacks


func add(damage_per_stack: float, stacks: int, expires_at: float) -> void:
	var dmg := damage_per_stack * stacks
	var n := _expiry.size()
	if n == _head or expires_at >= _expiry[n - 1]:
		_expiry.append(expires_at)
		_damage.append(dmg)
		_count.append(stacks)
	else:
		var i := maxi(_expiry.bsearch(expires_at, true), _head)
		_expiry.insert(i, expires_at)
		_damage.insert(i, dmg)
		_count.insert(i, stacks)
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
		_head = 0
		damage_sum = 0.0
		stack_count = 0
	elif _head > 64 and _head * 2 > n:
		_expiry = _expiry.slice(_head)
		_damage = _damage.slice(_head)
		_count = _count.slice(_head)
		_head = 0


func clear() -> void:
	prune(INF)


## Raw damage these stacks will still deal between `now` and `until`
## (used by the balance lab's bot to tell when a mutant is already done for).
func pending_damage(now: float, until: float) -> float:
	var total := 0.0
	for i in range(_head, _expiry.size()):
		var left := minf(_expiry[i], until) - now
		if left > 0.0:
			total += _damage[i] * floorf(left / Balance.TICK_INTERVAL)
	return total
