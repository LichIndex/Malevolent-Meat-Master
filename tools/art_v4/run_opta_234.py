#!/usr/bin/env python3
"""Runs Option A Steps 2 (manifest stage), 3 (all 43 mutants/bosses + 16 crowns),
and 4 (UI 9-slices + 65 icons + 12 cat coats), staging the unified art_manifest.gd into
scratch/art_manifest_opta.gd to avoid sandbox O_TRUNC issues, and restores main's ui_theme.tres."""
import os
import subprocess
import sys

sys.modules["numpy"] = None
sys.modules["numpy.typing"] = None

sys.path.insert(0, os.path.dirname(__file__))
import opta_step2_rig_stills_player as s2
import opta_step3_mutants_crowns as s3
import opta_step4_ui_cats as s4

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SCRATCH = r"C:\Users\Brian\.gemini\antigravity\brain\56634370-696a-4369-bcc8-bdff156d7ba8\scratch"
STAGE_MANIFEST = os.path.join(SCRATCH, "art_manifest_opta.gd")


def stage_manifest_patch_2():
    # Step 2 PNGs were already written! Re-run build_crunch_pig_truck_and_roof_tanks metadata quickly
    meta = s2.build_crunch_pig_truck_and_roof_tanks()
    # Temporarily redirect s2's manifest path to STAGE_MANIFEST
    orig_txt = open(os.path.join(ROOT, "data", "art_manifest.gd"), encoding="utf-8").read()
    open(STAGE_MANIFEST, "w", encoding="utf-8", newline="\n").write(orig_txt)

    old_join = os.path.join
    target_suffix = old_join("data", "art_manifest.gd")
    def redirected_join(*parts):
        res = old_join(*parts)
        if res.endswith(target_suffix):
            return STAGE_MANIFEST
        return res

    os.path.join = redirected_join
    try:
        s2.patch_manifest_step2(meta)
        s3.main()
        s4.main()
    finally:
        os.path.join = old_join

    # Also stage main's ui_theme.tres to scratch so we can write it cleanly
    tres_bytes = subprocess.check_output(["git", "show", "main:assets/ui/ui_theme.tres"])
    open(os.path.join(SCRATCH, "ui_theme_opta.tres"), "wb").write(tres_bytes)
    print("ALL_STEPS_2_3_4_COMPLETE! Staged manifest size:", os.path.getsize(STAGE_MANIFEST))


if __name__ == "__main__":
    stage_manifest_patch_2()
