#!/usr/bin/env python3
"""Unit tests for the LTX-2.5 propagation workflows and wrapper."""
import json
import os
import shutil
import tempfile
import unittest

import ltx_propagate as ltx


def fake_png_header(width, height, bit_depth=8, colour_type=2):
    return b"\x89PNG\r\n\x1a\n" + (13).to_bytes(4, "big") + b"IHDR" + \
        width.to_bytes(4, "big") + height.to_bytes(4, "big") + \
        bytes([bit_depth, colour_type, 0, 0, 0]) + b"\x00" * 4


def load_json(name):
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), name)
    with open(path, "r", encoding="utf-8") as fp:
        return json.load(fp)


class WorkflowTests(unittest.TestCase):
    def setUp(self):
        self.workflow = load_json("ltx_propagate_api.json")
        self.human = load_json("ltx_propagate.json")

    def test_api_workflow_contract(self):
        ltx.validate_workflow(self.workflow)
        self.assertEqual(len(self.workflow), 36)
        self.assertEqual(self.workflow["506"]["inputs"]["image_load_cap"], 1)
        self.assertEqual(self.workflow["506"]["inputs"]["skip_first_images"], 0)
        self.assertEqual(self.workflow["20"]["inputs"]["skip_first_images"], 1)
        self.assertEqual(self.workflow["20"]["inputs"]["image_load_cap"], 0)
        self.assertEqual(self.workflow["43"]["inputs"]["noise_seed"],
                         ltx.EXPECTED_SEED)
        self.assertEqual(self.workflow["504"]["inputs"]["image_1"], ["506", 0])
        self.assertEqual(self.workflow["504"]["inputs"]["image_2"], ["20", 0])
        self.assertNotIn("505", self.workflow)
        self.assertNotIn("506_optical", self.workflow)
        self.assertEqual(self.workflow["507"]["class_type"],
                         "LayerUtility: Pad Image Batch to 8n+1")
        self.assertEqual(self.workflow["507"]["inputs"]["images"], ["504", 0])
        self.assertEqual(self.workflow["507"]["inputs"]["multiplier"], 8)
        self.assertEqual(self.workflow["507"]["inputs"]["remainder"], 1)
        self.assertEqual(self.workflow["52"]["inputs"]["image"], ["507", 0])
        self.assertEqual(self.workflow["31"]["inputs"]["image"], ["513", 0])
        self.assertEqual(self.workflow["30"]["inputs"]["length"], ["52", 2])
        self.assertEqual(self.workflow["30"]["inputs"]["width"], ["509", 1])
        self.assertEqual(self.workflow["30"]["inputs"]["height"], ["510", 1])
        self.assertEqual(self.workflow["32"]["inputs"]["frames_number"], ["52", 2])
        self.assertEqual(self.workflow["508"]["class_type"],
                         "LayerUtility: Restore Pad Image Batch")
        self.assertEqual(self.workflow["508"]["inputs"]["images"], ["514", 0])
        self.assertEqual(self.workflow["508"]["inputs"]["original_batch_length"],
                         ["507", 1])
        self.assertEqual(self.workflow["48"]["inputs"]["images"], ["508", 0])
        self.assertEqual(self.workflow["509"]["class_type"], "ComfyMathExpression")
        self.assertEqual(self.workflow["509"]["inputs"]["expression"],
                         "ceil(a / 32) * 32")
        self.assertEqual(self.workflow["511"]["inputs"]["expression"],
                         "floor((a - b) / 2)")
        self.assertEqual(self.workflow["513"]["class_type"], "ImagePadKJ")
        self.assertEqual(self.workflow["513"]["inputs"]["pad_mode"], "edge_pixel")
        self.assertEqual(self.workflow["514"]["class_type"], "ImageCrop")
        self.assertEqual(self.workflow["514"]["inputs"]["x"], ["511", 1])
        self.assertEqual(self.workflow["514"]["inputs"]["y"], ["512", 1])

    def test_loader_counter_tamper_is_rejected(self):
        cases = [
            ("20", "skip_first_images", 0),
            ("20", "skip_first_images", 2),
            ("506", "image_load_cap", 0),
            ("506", "image_load_cap", 2),
            ("20", "image_load_cap", 1),
            ("506", "skip_first_images", 1),
        ]
        for node_id, field, value in cases:
            with self.subTest(node=node_id, field=field, value=value):
                wf = json.loads(json.dumps(self.workflow))
                wf[node_id]["inputs"][field] = value
                with self.assertRaises(ValueError):
                    ltx.validate_workflow(wf)

    def test_seed_tamper_is_rejected(self):
        wf = json.loads(json.dumps(self.workflow))
        wf["43"]["inputs"]["noise_seed"] = ltx.EXPECTED_SEED + 1
        with self.assertRaises(ValueError):
            ltx.validate_workflow(wf)

    def test_length_and_audio_wiring_tamper_is_rejected(self):
        wf = json.loads(json.dumps(self.workflow))
        wf["30"]["inputs"]["length"] = 33
        with self.assertRaises(ValueError):
            ltx.validate_workflow(wf)
        wf = json.loads(json.dumps(self.workflow))
        wf["32"]["inputs"]["frames_number"] = 33
        with self.assertRaises(ValueError):
            ltx.validate_workflow(wf)

    def test_padding_and_restore_wiring_tamper_is_rejected(self):
        cases = [
            ("507", "multiplier", 16),
            ("507", "remainder", 0),
            ("507", "images", ["504", 1]),
            ("52", "image", ["504", 0]),
            ("30", "length", ["52", 0]),
            ("30", "width", ["52", 0]),
            ("32", "frames_number", ["52", 1]),
            ("31", "image", ["507", 0]),
            ("508", "images", ["47", 0]),
            ("508", "original_batch_length", ["507", 0]),
            ("48", "images", ["47", 0]),
        ]
        for node_id, field, value in cases:
            with self.subTest(node=node_id, field=field, value=value):
                wf = json.loads(json.dumps(self.workflow))
                wf[node_id]["inputs"][field] = value
                with self.assertRaises(ValueError):
                    ltx.validate_workflow(wf)

    def test_spatial_pad_and_crop_wiring_tamper_is_rejected(self):
        cases = [
            ("509", "expression", "ceil(a / 16) * 16"),
            ("509", "values.a", ["52", 1]),
            ("510", "expression", "floor(a / 32) * 32"),
            ("511", "expression", "floor((a + b) / 2)"),
            ("511", "values.b", ["509", 1]),
            ("512", "values.a", ["510", 0]),
            ("513", "image", ["504", 0]),
            ("513", "pad_mode", "edge"),
            ("513", "target_width", ["52", 0]),
            ("513", "target_height", ["510", 0]),
            ("514", "image", ["47", 1]),
            ("514", "width", ["52", 1]),
            ("514", "height", ["52", 0]),
            ("514", "x", ["511", 0]),
            ("514", "y", ["512", 0]),
        ]
        for node_id, field, value in cases:
            with self.subTest(node=node_id, field=field, value=value):
                wf = json.loads(json.dumps(self.workflow))
                wf[node_id]["inputs"][field] = value
                with self.assertRaises(ValueError):
                    ltx.validate_workflow(wf)

    def test_human_workflow_has_corrected_counter_and_fixed_seed(self):
        self.assertEqual(len(self.human["nodes"]), 38)
        nodes = {n["id"]: n for n in self.human["nodes"]}
        self.assertEqual(nodes[20]["widgets_values_named"]["skip_first_images"], 1)
        self.assertEqual(nodes[20]["widgets_values"]["skip_first_images"], 1)
        self.assertEqual(nodes[20]["widgets_values_named"]["videopreview"]["params"]
                         ["skip_first_images"], 1)
        self.assertEqual(nodes[506]["widgets_values_named"]["image_load_cap"], 1)
        self.assertEqual(nodes[506]["widgets_values"]["image_load_cap"], 1)
        self.assertEqual(nodes[506]["widgets_values"]["videopreview"]["params"]
                         ["image_load_cap"], 1)
        self.assertEqual(nodes[43]["widgets_values"][1], "fixed")
        self.assertEqual(nodes[43]["widgets_values_named"]["control_after_generate"],
                         "fixed")
        self.assertEqual(nodes[43]["widgets_values"][0], ltx.EXPECTED_SEED)
        self.assertEqual(nodes[43]["widgets_values_named"]["noise_seed"],
                         ltx.EXPECTED_SEED)
        active_ids = {int(k) for k in self.workflow}
        for node_id in active_ids:
            self.assertEqual(nodes[node_id]["type"], self.workflow[str(node_id)]
                             ["class_type"])
        self.assertEqual(nodes[53]["mode"], 4)
        self.assertEqual(nodes[54]["mode"], 4)
        self.assertEqual(nodes[507]["type"], "LayerUtility: Pad Image Batch to 8n+1")
        self.assertEqual(nodes[507]["widgets_values"], [8, 1])
        self.assertEqual(nodes[507]["widgets_values_named"],
                         {"multiplier": 8, "remainder": 1})
        self.assertEqual(nodes[508]["type"], "LayerUtility: Restore Pad Image Batch")
        self.assertEqual([i["name"] for i in nodes[508]["inputs"]],
                         ["images", "original_batch_length"])
        self.assertEqual(nodes[52]["outputs"][2]["links"], [75, 76])
        self.assertEqual(nodes[30]["inputs"][2]["link"], 75)
        self.assertEqual(nodes[32]["inputs"][0]["link"], 76)
        self.assertEqual(nodes[509]["type"], "ComfyMathExpression")
        self.assertEqual(nodes[510]["type"], "ComfyMathExpression")
        self.assertEqual(nodes[511]["type"], "ComfyMathExpression")
        self.assertEqual(nodes[512]["type"], "ComfyMathExpression")
        self.assertEqual(nodes[513]["type"], "ImagePadKJ")
        self.assertEqual(nodes[513]["widgets_values_named"]["pad_mode"],
                         "edge_pixel")
        self.assertEqual(nodes[513]["inputs"][2]["link"], 917)
        self.assertEqual(nodes[513]["inputs"][3]["link"], 918)
        self.assertEqual(nodes[514]["type"], "ImageCrop")
        self.assertEqual([i["name"] for i in nodes[514]["inputs"]],
                         ["image", "width", "height", "x", "y"])
        self.assertEqual(nodes[30]["inputs"][0]["link"], 52)
        self.assertEqual(nodes[30]["inputs"][1]["link"], 53)
        self.assertEqual(nodes[52]["outputs"][0]["links"], [911, 914, 921])
        self.assertEqual(nodes[52]["outputs"][1]["links"], [912, 916, 922])

    def test_api_and_human_prompt_and_model_values(self):
        self.assertEqual(self.workflow["10"]["inputs"]["text"], ltx.EXPECTED_PROMPT)
        self.assertEqual(self.workflow["11"]["inputs"]["text"], ltx.EXPECTED_NEGATIVE)
        self.assertEqual(self.workflow["1"]["inputs"]["unet_name"],
                         "ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors")
        self.assertEqual(self.workflow["2"]["inputs"]["lora_name"],
                         "LTX/LTX25_Ripple_v11.safetensors")
        self.assertEqual(self.workflow["4"]["inputs"]["clip_name"],
                         "gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors")
        self.assertEqual(self.workflow["5"]["inputs"]["vae_name"],
                         "ltx-2.5-video-vae-conv-bf16.safetensors")
        self.assertEqual(self.workflow["6"]["inputs"]["vae_name"],
                         "ltx-2.5-audio-vae-bf16.safetensors")


class DirectoryTests(unittest.TestCase):
    def test_loader_selection_first_one_second_rest(self):
        with tempfile.TemporaryDirectory() as tmp:
            first = os.path.join(tmp, "first")
            second = os.path.join(tmp, "second")
            os.makedirs(first)
            os.makedirs(second)
            for i in range(12):
                open(os.path.join(first, "frame_%03d.png" % i), "wb").close()
                open(os.path.join(second, "frame_%03d.png" % i), "wb").close()
            fa, sa, fu, su = ltx.selected_files(first, second)
            self.assertEqual(len(fa), 12)
            self.assertEqual(len(sa), 12)
            self.assertEqual(fu, ["frame_000.png"])
            self.assertEqual([n for n in su],
                             ["frame_%03d.png" % i for i in range(1, 12)])
            self.assertEqual(len(su), 11)

    def test_first_directory_single_frame_and_nested_path(self):
        with tempfile.TemporaryDirectory() as tmp:
            first = os.path.join(tmp, "minimax", "WSA", "ACCEPT.WSA")
            second = os.path.join(tmp, "SeedVR", "WSA", "ACCEPT.WSA")
            os.makedirs(first)
            os.makedirs(second)
            open(os.path.join(first, "frame_000.png"), "wb").close()
            for i in range(12):
                open(os.path.join(second, "frame_%03d.png" % i), "wb").close()
            _, _, fu, su = ltx.selected_files(first, second)
            self.assertEqual(fu, ["frame_000.png"])
            self.assertEqual(su[0], "frame_001.png")
            self.assertEqual(su[-1], "frame_011.png")

    def test_bad_second_directory_single_frame(self):
        with tempfile.TemporaryDirectory() as tmp:
            first = os.path.join(tmp, "f")
            second = os.path.join(tmp, "s")
            os.makedirs(first)
            os.makedirs(second)
            open(os.path.join(first, "frame_000.png"), "wb").close()
            open(os.path.join(second, "frame_000.png"), "wb").close()
            with self.assertRaises(RuntimeError):
                ltx.selected_files(first, second)

    def test_host_to_comfy_mapping(self):
        host = "/home/vaskes/lolbuild/lolbuild/AssetsImproved/WSA/ACCEPT.WSA"
        self.assertEqual(ltx.host_to_comfy_dir(host),
                         "/app/ComfyUI/input/lolbuild/lolbuild/AssetsImproved/"
                         "WSA/ACCEPT.WSA")
        host2 = "/home/vaskes/lolbuild/lolbuild/qwen21_x4/WSA/ACCEPT.WSA"
        self.assertEqual(ltx.host_to_comfy_dir(host2),
                         "/app/ComfyUI/input/lolbuild/lolbuild/qwen21_x4/"
                         "WSA/ACCEPT.WSA")
        with self.assertRaises(RuntimeError):
            ltx.host_to_comfy_dir("/tmp/outside")

    def test_padding_and_restored_output_frames(self):
        self.assertEqual(ltx.padded_ltx_frames(11), 17)
        self.assertEqual(ltx.padded_ltx_frames(12), 17)
        self.assertEqual(ltx.padded_ltx_frames(17), 17)
        self.assertEqual(ltx.padded_ltx_frames(9), 9)
        self.assertEqual(ltx.padded_ltx_frames(8), 9)
        self.assertEqual(ltx.padded_ltx_frames(1), 1)
        self.assertEqual(ltx.padded_ltx_frames(0), 0)
        for frames in range(1, 100):
            padded = ltx.padded_ltx_frames(frames)
            self.assertGreaterEqual(padded, frames)
            self.assertEqual((padded - 1) % 8, 0)
            self.assertLess(padded - frames, 8)
        self.assertEqual(ltx.expected_output_frames(11), 12)
        self.assertEqual(ltx.expected_output_frames(12), 13)
        self.assertEqual(ltx.expected_output_frames(17), 18)
        self.assertEqual(ltx.expected_output_frames(1), 2)
        self.assertEqual(ltx.expected_output_frames(0), 0)

    def test_spatial_padding_and_crop_formula(self):
        cases = [
            (128, 80, 128, 96, 0, 8),
            (640, 460, 640, 480, 0, 10),
            (252, 396, 256, 416, 2, 10),
            (268, 44, 288, 64, 10, 10),
            (704, 480, 704, 480, 0, 0),
            (1280, 800, 1280, 800, 0, 0),
        ]
        for width, height, want_w, want_h, want_x, want_y in cases:
            padded_w = ((width + 31) // 32) * 32
            padded_h = ((height + 31) // 32) * 32
            offset_x = (padded_w - width) // 2
            offset_y = (padded_h - height) // 2
            self.assertEqual((padded_w, padded_h), (want_w, want_h))
            self.assertEqual((offset_x, offset_y), (want_x, want_y))
            self.assertEqual(padded_w % 32, 0)
            self.assertEqual(padded_h % 32, 0)
            self.assertGreaterEqual(padded_w, 64)
            self.assertGreaterEqual(padded_h, 64)
            self.assertEqual(offset_x + width + offset_x, padded_w)
            self.assertEqual(offset_y + height + offset_y, padded_h)

    def test_scenario_resolution(self):
        args = ltx.parse_args(["--scenario", "qwen_seedvr", "--member",
                               "ACCEPT.WSA"])
        jobs = ltx.resolve_jobs(args)
        self.assertEqual(len(jobs), 1)
        scenario, first_dir, second_dir, out_root, member = jobs[0]
        self.assertEqual(scenario, "qwen_seedvr")
        self.assertEqual(first_dir,
                         "/home/vaskes/lolbuild/lolbuild/qwen21_x4/WSA/ACCEPT.WSA")
        self.assertEqual(second_dir,
                         "/home/vaskes/lolbuild/lolbuild/AssetsImproved/WSA/ACCEPT.WSA")
        self.assertTrue(out_root.endswith("/ltx_prop_qwen_seedvr"))
        self.assertEqual(member, "ACCEPT.WSA")

    def test_qwen_qwen_scenario_resolution(self):
        args = ltx.parse_args(["--scenario", "qwen_qwen", "--member",
                               "ACCEPT.WSA"])
        jobs = ltx.resolve_jobs(args)
        self.assertEqual(len(jobs), 1)
        scenario, first_dir, second_dir, out_root, member = jobs[0]
        self.assertEqual(scenario, "qwen_qwen")
        self.assertEqual(first_dir,
                         "/home/vaskes/lolbuild/lolbuild/qwen21_x4/WSA/ACCEPT.WSA")
        self.assertEqual(second_dir,
                         "/home/vaskes/lolbuild/lolbuild/qwen21_x4/WSA/ACCEPT.WSA")
        self.assertTrue(out_root.endswith("/ltx_prop_qwen_qwen"))
        self.assertEqual(member, "ACCEPT.WSA")
        self.assertEqual(ltx.SCENARIOS["qwen_qwen"]["first_pack"], "qwen21_x4")
        self.assertEqual(ltx.SCENARIOS["qwen_qwen"]["second_pack"], "qwen21_x4")


class PngContractTests(unittest.TestCase):
    def test_png_header_and_validation(self):
        data = fake_png_header(704, 480, 8, 2)
        info = ltx.validate_final_png(data)
        self.assertEqual((info.width, info.height), (704, 480))
        self.assertEqual(ltx.validate_final_png(fake_png_header(704, 480, 8, 6))
                         .colour_type, 6)
        with self.assertRaises(ValueError):
            ltx.parse_png_header(b"not a png")
        with self.assertRaises(ltx.OutputValidationError):
            ltx.validate_final_png(fake_png_header(704, 480, 16, 2))
        with self.assertRaises(ltx.OutputValidationError):
            ltx.validate_final_png(fake_png_header(704, 480, 8, 4))
        expected = ltx.PngInfo(704, 480, 8, 2)
        with self.assertRaises(ltx.OutputValidationError):
            ltx.validate_final_png(fake_png_header(703, 480, 8, 2), expected)
        with self.assertRaises(ltx.OutputValidationError):
            ltx.validate_final_png(fake_png_header(704, 481, 8, 2), expected)


if __name__ == "__main__":
    unittest.main()
