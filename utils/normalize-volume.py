#!/usr/bin/env nix-shell
#!nix-shell -i python3 -p python3 ffmpeg
"""Recursively set the average (mean) volume of all audio files in a directory.

For each file the mean volume is measured with ffmpeg's `volumedetect`, then a
constant gain of (target - mean) dB is applied. A limiter is added after the
gain so boosted peaks don't clip.

Files are rewritten in place (via a temp file) unless --suffix/--output-dir is used.
"""

import argparse
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

AUDIO_EXTS = {
    ".mp3", ".wav", ".flac", ".ogg", ".oga", ".opus", ".m4a", ".aac",
    ".wma", ".aiff", ".aif", ".ape", ".wv", ".mka",
}

MEAN_RE = re.compile(r"mean_volume:\s*(-?[\d.]+|-?inf)\s*dB")


def measure_mean_volume(path: Path):
    """Return mean volume in dB, or None if it can't be measured (e.g. silence)."""
    proc = subprocess.run(
        ["ffmpeg", "-hide_banner", "-nostats", "-i", str(path),
         "-vn", "-af", "volumedetect", "-f", "null", "-"],
        capture_output=True, text=True,
    )
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr.strip().splitlines()[-1] if proc.stderr else "ffmpeg failed")
    m = MEAN_RE.search(proc.stderr)
    if not m or "inf" in m.group(1):
        return None
    return float(m.group(1))


def apply_gain(src: Path, dst: Path, gain_db: float, limit: bool):
    filt = f"volume={gain_db:.3f}dB"
    if limit and gain_db > 0:
        filt += ",alimiter=limit=0.98:level=disabled"

    base = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-i", str(src)]
    tail = ["-af", filt, "-map_metadata", "0", str(dst)]

    # Try keeping everything (cover art etc.); fall back to audio only.
    attempts = [
        base + ["-map", "0", "-c:v", "copy"] + tail,
        base + ["-map", "0:a"] + tail,
    ]
    last_err = ""
    for cmd in attempts:
        proc = subprocess.run(cmd, capture_output=True, text=True)
        if proc.returncode == 0:
            return
        last_err = proc.stderr.strip()
    raise RuntimeError(last_err or "ffmpeg failed")


def find_files(root: Path, exts):
    for dirpath, _, names in os.walk(root):
        for n in sorted(names):
            p = Path(dirpath) / n
            if p.suffix.lower() in exts:
                yield p


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("directory", type=Path)
    ap.add_argument("-t", "--target", type=float, default=-20.0,
                    help="desired mean volume in dB (default: -20)")
    ap.add_argument("--tolerance", type=float, default=0.5,
                    help="skip files already within this many dB of target (default: 0.5)")
    ap.add_argument("-o", "--output-dir", type=Path,
                    help="write results here (mirroring structure) instead of overwriting")
    ap.add_argument("--no-limiter", action="store_true",
                    help="don't apply a limiter when boosting (may clip)")
    ap.add_argument("-n", "--dry-run", action="store_true",
                    help="only print what would be done")
    ap.add_argument("--ext", action="append",
                    help="extra extension to include (e.g. --ext .webm); repeatable")
    args = ap.parse_args()

    if not args.directory.is_dir():
        sys.exit(f"Not a directory: {args.directory}")
    if args.target > 0:
        sys.exit("Target mean volume must be <= 0 dB")

    exts = set(AUDIO_EXTS)
    for e in args.ext or []:
        exts.add(e.lower() if e.startswith(".") else "." + e.lower())

    root = args.directory.resolve()
    out_root = args.output_dir.resolve() if args.output_dir else None
    done = skipped = failed = 0

    for f in find_files(root, exts):
        rel = f.relative_to(root)
        try:
            mean = measure_mean_volume(f)
            if mean is None:
                print(f"SKIP  {rel}: silent")
                skipped += 1
                continue
            gain = args.target - mean
            if abs(gain) <= args.tolerance and not out_root:
                print(f"OK    {rel}: mean {mean:.1f} dB (within tolerance)")
                skipped += 1
                continue

            print(f"{'WOULD ' if args.dry_run else ''}FIX   {rel}: mean {mean:.1f} dB -> {args.target:.1f} dB ({gain:+.1f} dB)")
            if args.dry_run:
                continue

            if out_root:
                final = out_root / rel
                final.parent.mkdir(parents=True, exist_ok=True)
            else:
                final = f

            # Temp file in the destination dir, same extension so ffmpeg picks the right muxer.
            fd, tmp_name = tempfile.mkstemp(dir=final.parent, prefix=".norm-", suffix=f.suffix)
            os.close(fd)
            tmp = Path(tmp_name)
            try:
                apply_gain(f, tmp, gain, limit=not args.no_limiter)
                os.replace(tmp, final)
            finally:
                if tmp.exists():
                    tmp.unlink()
            done += 1
        except Exception as e:
            print(f"FAIL  {rel}: {e}", file=sys.stderr)
            failed += 1

    print(f"\nProcessed: {done}, skipped: {skipped}, failed: {failed}")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
