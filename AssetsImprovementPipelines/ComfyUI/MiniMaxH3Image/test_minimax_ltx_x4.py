#!/usr/bin/env python3
"""Unit tests for minimax_ltx_x4.py (standard library unittest)."""

import json
import os
import struct
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import minimax_ltx_x4 as minimax  # noqa: E402


def fake_png_header(width, height, bit=8, colour=6):
    return (minimax.PNG_MAGIC + b"\x00\x00\x00\rIHDR"
            + struct.pack(">II", width, height)
            + bytes([bit, colour, 0, 0, 0]) + b"\x00" * 8)


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        path = os.path.join(HERE, "minimax_h3_i2i_api.json")
        with open(path, encoding="utf-8") as handle:
            self.workflow = json.load(handle)

    def test_attachment_passes_validation(self):
        minimax.validate_workflow(self.workflow)
        self.assertEqual(len(self.workflow), 25)

    def test_tampered_seed_is_rejected(self):
        workflow = json.loads(json.dumps(self.workflow))
        workflow["38"]["inputs"]["seed"] = 1030863901444497
        with self.assertRaises(ValueError):
            minimax.validate_workflow(workflow)

    def test_tampered_resize_mode_is_rejected(self):
        for mode in ("resize", "pad_edge", "crop"):
            with self.subTest(mode=mode):
                workflow = json.loads(json.dumps(self.workflow))
                workflow["65"]["inputs"]["keep_proportion"] = mode
                with self.assertRaises(ValueError):
                    minimax.validate_workflow(workflow)

    def test_tampered_prompt_is_rejected(self):
        workflow = json.loads(json.dumps(self.workflow))
        workflow["43"]["inputs"]["value"] = "Improve picture quality"
        with self.assertRaises(ValueError):
            minimax.validate_workflow(workflow)

    def test_randomize_seed_control_is_rejected(self):
        workflow = json.loads(json.dumps(self.workflow))
        workflow["38"]["inputs"]["control_after_generate"] = "randomize"
        with self.assertRaises(ValueError):
            minimax.validate_workflow(workflow)

    def test_human_and_api_graphs_agree(self):
        with open(os.path.join(HERE, "minimax_h3_i2i.json"),
                  encoding="utf-8") as handle:
            human = json.load(handle)
        nodes = {node["id"]: node for node in human["nodes"]}
        logical = {i: node for i, node in nodes.items()
                   if node["type"] != "MarkdownNote"}
        self.assertEqual(len(logical), len(self.workflow))
        links = {link[0]: link for link in human["links"]}
        self.assertEqual(set(str(i) for i in logical), set(self.workflow))
        for node_id, node in sorted(logical.items()):
            api = self.workflow[str(node_id)]
            self.assertEqual(api["class_type"], node["type"])
            if node_id == 38:
                self.assertEqual(node["widgets_values"][0],
                                 self.workflow["38"]["inputs"]["seed"])
                self.assertEqual(node["widgets_values"][1], "fixed")
                self.assertEqual(
                    node["widgets_values_named"]["control_after_generate"],
                    "fixed")
                self.assertEqual(node["widgets_values_named"]["seed"],
                                 self.workflow["38"]["inputs"]["seed"])
            if node_id == 65:
                self.assertEqual(node["widgets_values"][3], "stretch")
                self.assertEqual(node["widgets_values_named"]["keep_proportion"],
                                 "stretch")
                self.assertEqual(api["inputs"]["keep_proportion"], "stretch")
            human_inputs = {item["name"]: item
                            for item in node.get("inputs", [])}
            for key, value in api["inputs"].items():
                if key in human_inputs:
                    link_id = human_inputs[key].get("link")
                    if link_id is not None:
                        _, origin, slot, _, _, _ = links[link_id]
                        self.assertEqual(value, [str(origin), slot],
                                         "%s.%s" % (node_id, key))
                    else:
                        self.assertEqual(
                            value,
                            node.get("widgets_values_named", {}).get(key),
                            "%s.%s" % (node_id, key))
                else:
                    self.assertEqual(
                        value,
                        node.get("widgets_values_named", {}).get(key),
                        "%s.%s" % (node_id, key))
            for key, item in human_inputs.items():
                if item.get("link") is not None:
                    self.assertIn(key, api["inputs"],
                                  "%s.%s missing from API" % (node_id, key))


class PackAndStateTests(unittest.TestCase):
    def test_discover_first_frames_mirrors_nested_paths(self):
        with tempfile.TemporaryDirectory() as root:
            rel_paths = [
                "CPS/A.CPS/frame_000.png",
                "CPS/BRIDGE.CPS/frame_000.png",
                "CPS/BRIDGE.CPS/ENG_INTRO3.PAK/frame_000.png",
                "CPS/BRIDGE.CPS/ENG_INTRO3.PAK/frame_001.png",
                "WSA/X.WSA/frame_000.png",
                "WSA/X.WSA/frame_001.png",
                "WSA/WRITE3E.WSA/frame_000.png",
                "WSA/WRITE3E.WSA/ENG_GENERAL.PAK/frame_000.png",
                "WSA/WRITE3E.WSA/ENG_GENERAL.PAK/frame_010.png",
                "WSA/EMPTY.WSA/readme.txt",
            ]
            for rel in rel_paths:
                path = os.path.join(root, *rel.split("/"))
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "wb") as handle:
                    handle.write(b"x")
            tasks = minimax.discover_tasks(root)
            self.assertEqual(
                [task.rel for task in tasks],
                ["CPS/A.CPS/frame_000.png",
                 "CPS/BRIDGE.CPS/ENG_INTRO3.PAK/frame_000.png",
                 "CPS/BRIDGE.CPS/frame_000.png",
                 "WSA/WRITE3E.WSA/ENG_GENERAL.PAK/frame_000.png",
                 "WSA/WRITE3E.WSA/frame_000.png",
                 "WSA/X.WSA/frame_000.png"])

    def test_missing_first_frame_is_an_error(self):
        with tempfile.TemporaryDirectory() as root:
            path = os.path.join(root, "WSA", "BAD.WSA", "frame_001.png")
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "wb") as handle:
                handle.write(b"x")
            with self.assertRaises(ValueError):
                minimax.discover_tasks(root)

    def test_kinds_selection(self):
        with tempfile.TemporaryDirectory() as root:
            for rel in ("CPS/A.CPS/frame_000.png",
                        "WSA/X.WSA/frame_000.png"):
                path = os.path.join(root, *rel.split("/"))
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with open(path, "wb") as handle:
                    handle.write(b"x")
            tasks = minimax.discover_tasks(root, ["CPS"])
            self.assertEqual([t.rel for t in tasks],
                             ["CPS/A.CPS/frame_000.png"])

    def test_png_header_and_final_validation(self):
        data = fake_png_header(704, 480)
        info = minimax.parse_png_header(data)
        self.assertEqual((info.width, info.height, info.bit_depth,
                          info.colour_type), (704, 480, 8, 6))
        self.assertEqual(minimax.validate_final_png(data, 704, 480), info)
        with self.assertRaises(ValueError):
            minimax.validate_final_png(data, 640, 480)
        with self.assertRaises(ValueError):
            minimax.validate_final_png(fake_png_header(704, 480, colour=2),
                                       704, 480)
        with self.assertRaises(minimax.OutputValidationError):
            minimax.validate_final_png(fake_png_header(704, 479), 704, 480)
        with self.assertRaises(minimax.OutputValidationError):
            minimax.validate_final_png(fake_png_header(705, 480), 704, 480)

    def test_state_roundtrip_and_plan(self):
        with tempfile.TemporaryDirectory() as root:
            source_root = os.path.join(root, "AssetsImproved")
            out_root = os.path.join(root, "minimax_ltx_x4")
            source = os.path.join(source_root, "CPS", "A.CPS",
                                  "frame_000.png")
            target = os.path.join(out_root, "CPS", "A.CPS",
                                  "frame_000.png")
            os.makedirs(os.path.dirname(source), exist_ok=True)
            os.makedirs(os.path.dirname(target), exist_ok=True)
            with open(source, "wb") as handle:
                handle.write(fake_png_header(320, 200))
            with open(target, "wb") as handle:
                handle.write(fake_png_header(320, 200))
            task = minimax.Task("CPS/A.CPS/frame_000.png", source)
            state = {}
            action, _target, info, source_sha = minimax.plan_task(
                task, state, out_root, force=False)
            self.assertEqual(action, "up_to_date" if
                             os.path.getmtime(target) <
                             os.path.getmtime(source) else "adopted")
            if action == "adopted":
                state_path = os.path.join(out_root, minimax.STATE_NAME)
                minimax.save_state(state_path, state)
                loaded = minimax.load_state(state_path)
                self.assertEqual(loaded, state)
                action2, _, _, _ = minimax.plan_task(
                    task, loaded, out_root, force=False)
                self.assertEqual(action2, "up_to_date")
                state[task.rel] = minimax.StateEntry(
                    "0" * 64, state[task.rel].sha256_output,
                    info.width, info.height, info.colour_type, "2026-12-22")
                action3, _, _, _ = minimax.plan_task(
                    task, state, out_root, force=False)
                self.assertEqual(action3, "work")
            else:
                action_force, _, _, _ = minimax.plan_task(
                    task, {}, out_root, force=True)
                self.assertEqual(action_force, "work")


if __name__ == "__main__":
    unittest.main()
