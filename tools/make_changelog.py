#!/usr/bin/env python3
"""The changelog of the project out of the history of the repository.

The tool reads the history of the repository and writes the file
CHANGELOG.md: every commit is an entry, the kind of the commit and its title
are the header of the entry, the rest of the message of the commit is the
text under it.  The releases are the tags of the repository: the note of a
release is the message of the commit of its tag, and the commits of the
release are listed under it.

    python3 tools/make_changelog.py --out CHANGELOG.md

The file is made without the date of the making, so that the file changes
only when the history of the repository changes.
"""
import argparse
import os
import re
import subprocess
import sys

HEADER = re.compile(r"^(?P<kind>[A-Za-z_][A-Za-z0-9_-]*)"
                    r"(?:\((?P<scope>[^)]*)\))?:\s*(?P<rest>.*)$")


def commits(repo):
    """Every commit of the repository: the newest first."""
    raw = subprocess.run(
        ["git", "-C", repo, "log", "--date=short",
         "--format=%H%x1f%ad%x1f%B%x1e"],
        stdout=subprocess.PIPE, check=True).stdout.decode("utf-8", "replace")
    out = []
    for chunk in raw.split("\x1e"):
        chunk = chunk.strip("\n")
        if not chunk:
            continue
        parts = chunk.split("\x1f")
        if len(parts) < 3:
            continue
        full, date, message = parts[0], parts[1], parts[2]
        lines = message.split("\n")
        subject = lines[0].strip()
        body = "\n".join(lines[1:]).strip()
        out.append({"hash": full[:8], "date": date, "subject": subject,
                    "body": body})
    return out


def tags(repo):
    """The tags of the repository: the name, the commit and the date."""
    raw = subprocess.run(
        ["git", "-C", repo, "tag", "--sort=creatordate",
         "--format=%(refname:short)\x1f%(objectname)\x1f%(creatordate:short)"],
        stdout=subprocess.PIPE, check=True).stdout.decode("utf-8", "replace")
    out = []
    for line in raw.split("\n"):
        if not line.strip():
            continue
        parts = line.split("\x1f")
        if len(parts) < 3:
            continue
        # the tag of a release can be annotated: the commit of it is the one
        # the tag points at
        commit = subprocess.run(
            ["git", "-C", repo, "rev-list", "-n", "1", parts[0]],
            stdout=subprocess.PIPE, check=True).stdout.decode("utf-8").strip()
        if not commit:
            continue
        out.append({"name": parts[0], "hash": commit[:8], "date": parts[2]})
    return out


def parse_subject(subject):
    """The kind of the commit, its scope, its title and the rest of the
    message (the part of the subject behind the dash).
    """
    match = HEADER.match(subject)
    if not match:
        return "", "", subject, ""
    kind = match.group("kind")
    scope = match.group("scope") or ""
    rest = match.group("rest")
    title, _, tail = rest.partition(" -- ")
    return kind, scope, title.strip(), tail.strip()


def text_of(commit):
    """The text of the message of the commit: the rest of the subject and
    the body of it.
    """
    _, _, _, tail = parse_subject(commit["subject"])
    body = commit["body"]
    if tail and body:
        return tail + "\n\n" + body
    return tail or body


def entry(commit, with_body=True):
    """The lines of the entry of a commit."""
    kind, scope, title, _ = parse_subject(commit["subject"])
    if not kind:
        # the commits of the first weeks have no kind in their subject
        lines = ["- %s (`%s`)" % (title, commit["hash"])]
    else:
        head = kind if not scope else "%s(%s)" % (kind, scope)
        lines = ["- **%s** — %s (`%s`)" % (head, title, commit["hash"])]
    if with_body:
        body = text_of(commit)
        if body:
            for line in body.split("\n"):
                lines.append("  " + line if line.strip() else "")
    return lines

INTRO = """# Changelog

The history of the port of *Lands of Lore: The Throne of Chaos*.

Every entry is a commit of the repository: the kind of the commit and its
title are the header of the entry, the rest of the message of the commit is
the text under it.  The releases are the tags of the repository: the note of
a release is the message of the commit of its tag.

The file is made by the tool `tools/make_changelog.py` out of the history of
the repository:

    python3 tools/make_changelog.py --out CHANGELOG.md
"""

def partition(history, marks):
    """The commits that are after the last release and the commits of every
    release: the history is read from the newest commit and the release
    changes at the commit of its tag.
    """
    tag_by_hash = {mark["hash"]: mark for mark in marks
                   if mark["name"].startswith("v")}
    unreleased = []
    releases = {}
    order = []
    current = None
    for commit in history:
        mark = tag_by_hash.get(commit["hash"])
        if mark:
            current = mark
            releases.setdefault(mark["name"], [])
            order.append(mark)
        if current is None:
            unreleased.append(commit)
        else:
            releases[current["name"]].append(commit)
    return unreleased, releases, order

def build(repo):
    """The text of the changelog."""
    history = commits(repo)
    marks = tags(repo)
    unreleased, releases, order = partition(history, marks)
    lines = INTRO.split("\n")

    # the commits that are after the last release
    lines.append("## Unreleased")
    lines.append("")
    if order:
        lines.append("The commits that are after the release %s." % order[0]["name"])
    else:
        lines.append("Every commit of the repository.")
    lines.append("")
    last_date = None
    for commit in unreleased:
        if commit["date"] != last_date:
            last_date = commit["date"]
            lines.append("### %s" % last_date)
            lines.append("")
        lines.extend(entry(commit))
        lines.append("")

    # the releases: the note of the release and the commits of it
    for index, mark in enumerate(order):
        lines.append("## %s — %s" % (mark["name"], mark["date"]))
        lines.append("")
        commit = None
        for candidate in history:
            if candidate["hash"] == mark["hash"]:
                commit = candidate
                break
        note = text_of(commit) if commit else ""
        if note:
            for line in note.split("\n"):
                lines.append(line)
            lines.append("")
        lines.append("### The commits of the release")
        lines.append("")
        of_release = releases.get(mark["name"], [])
        if index == len(order) - 1:
            # the oldest release: the commits that are before it are the
            # history of the project before any release
            of_release = of_release[:1]
        for candidate in of_release:
            lines.extend(entry(candidate, with_body=False))
        lines.append("")

    # the history that is before the first release
    if order:
        oldest = releases.get(order[-1]["name"], [])
        if len(oldest) > 1:
            lines.append("## The history before the first release")
            lines.append("")
            for candidate in oldest[1:]:
                lines.extend(entry(candidate, with_body=False))
            lines.append("")
    return "\n".join(lines).rstrip() + "\n", len(history)

def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--repo", default=os.path.dirname(os.path.dirname(
                        os.path.dirname(os.path.abspath(__file__)))),
                        help="the tree of the repository")
    parser.add_argument("--out", default="CHANGELOG.md",
                        help="the file of the changelog")
    args = parser.parse_args()

    try:
        text, count = build(args.repo)
    except subprocess.CalledProcessError as error:
        print("the history of the repository is not there: %s" % error,
              file=sys.stderr)
        return 1
    with open(args.out, "w", encoding="utf-8") as handle:
        handle.write(text)
    print("the changelog: %s (%d commits, %d bytes)"
          % (args.out, count, len(text)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
