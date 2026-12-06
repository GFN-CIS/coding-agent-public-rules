"""Self-test for check-skills.py using throwaway directory trees."""
import importlib.util
import shutil
import tempfile
import unittest
from pathlib import Path

# load by path: the hyphen in check-skills.py makes it unimportable by name
_spec = importlib.util.spec_from_file_location(
    "check_skills", Path(__file__).resolve().parent / "check-skills.py")
check_skills = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(check_skills)


def write(root, rel, text):
    path = root / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def make_passing_tree(root):
    write(root, "gfn-code/SKILL.md",
          "---\nname: gfn-code\ndescription: Use when changing code\n---\nbody\n")
    write(root, "README.md", "# rules\n")


class CheckSkillsTest(unittest.TestCase):
    def setUp(self):
        self.root = Path(tempfile.mkdtemp())

    def tearDown(self):
        shutil.rmtree(self.root)

    def check(self):
        return check_skills.collect_errors(self.root)

    def test_passing_tree(self):
        make_passing_tree(self.root)
        self.assertEqual(self.check(), [])

    def test_missing_frontmatter(self):
        write(self.root, "gfn-code/SKILL.md", "body only\n")
        self.assertTrue(any("frontmatter" in e for e in self.check()))

    def test_missing_name(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\ndescription: Use when changing code\n---\n")
        self.assertTrue(any("no 'name'" in e for e in self.check()))

    def test_empty_description(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription:\n---\n")
        self.assertTrue(any("no non-empty 'description'" in e for e in self.check()))

    def test_name_differs_from_directory(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-other\ndescription: Use when x\n---\n")
        self.assertTrue(any("does not match directory" in e for e in self.check()))

    def test_bad_name_pattern(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: Code\ndescription: Use when x\n---\n")
        self.assertTrue(any("does not match pattern" in e for e in self.check()))

    def test_duplicate_names(self):
        write(self.root, "gfn-a/SKILL.md",
              "---\nname: gfn-a\ndescription: Use when x\n---\n")
        write(self.root, "gfn-b/SKILL.md",
              "---\nname: gfn-a\ndescription: Use when y\n---\n")
        self.assertTrue(any("duplicate skill name 'gfn-a'" in e for e in self.check()))

    def test_nested_skill(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when x\n---\n")
        write(self.root, "gfn-code/nested/SKILL.md",
              "---\nname: gfn-nested\ndescription: Use when x\n---\n")
        self.assertTrue(any("must live directly under" in e for e in self.check()))

    def test_stray_root_rule(self):
        make_passing_tree(self.root)
        write(self.root, "python.md", "# old-style rule\n")
        self.assertTrue(any("python.md" in e for e in self.check()))

    def test_skill_dir_without_skill_md(self):
        make_passing_tree(self.root)
        write(self.root, "gfn-foo/skill.md", "misspelled\n")
        self.assertTrue(any("gfn-foo/" in e for e in self.check()))

    def test_readme_with_description(self):
        make_passing_tree(self.root)
        write(self.root, "README.md",
              "---\nname: readme\ndescription: Use when x\n---\n")
        self.assertTrue(any("README.md" in e for e in self.check()))

    def test_block_scalar_description(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: >\n  Use when changing\n  code\n---\nbody\n")
        self.assertEqual(self.check(), [])
        meta, err = check_skills.parse_frontmatter(
            (self.root / "gfn-code" / "SKILL.md").read_text(encoding="utf-8"))
        self.assertIsNone(err)
        self.assertEqual(meta["description"].strip(), "Use when changing code")

    def test_empty_body(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when changing code\n---\n")
        self.assertTrue(any("body is empty" in e for e in self.check()))

    def test_description_too_long(self):
        write(self.root, "gfn-code/SKILL.md",
              f"---\nname: gfn-code\ndescription: {'x' * 1025}\n---\nbody\n")
        self.assertTrue(any("description exceeds 1024" in e for e in self.check()))

    def test_unknown_referenced_id(self):
        make_passing_tree(self.root)
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when changing code\n---\nsee `gfn-nope`\n")
        errors = self.check()
        self.assertTrue(any("gfn-nope" in e for e in errors))
        self.assertTrue(any("gfn-code/SKILL.md" in e for e in errors))

    def test_agents_md_allowed(self):
        make_passing_tree(self.root)
        write(self.root, "AGENTS.md", "# agent instructions\n")
        self.assertEqual(self.check(), [])

    def test_metadata_not_mapping(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when changing code\nmetadata: nope\n---\nbody\n")
        self.assertTrue(any("metadata must be a mapping" in e for e in self.check()))

    def test_indented_delimiter_rejected_like_the_plugin_loader(self):
        write(self.root, "gfn-code/SKILL.md",
              " ---\nname: gfn-code\ndescription: Use when changing code\n---\nbody\n")
        self.assertTrue(any("missing frontmatter" in e for e in self.check()))

    def test_trailing_space_after_delimiter_accepted(self):
        write(self.root, "gfn-code/SKILL.md",
              "--- \nname: gfn-code\ndescription: Use when changing code\n---\t\nbody\n")
        self.assertEqual(self.check(), [])

    def test_byte_order_mark_accepted_like_the_plugin_loader(self):
        write(self.root, "gfn-code/SKILL.md",
              "\ufeff---\nname: gfn-code\ndescription: Use when changing code\n---\nbody\n")
        self.assertEqual(self.check(), [])

    def test_autoinvoke_not_boolean(self):
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when x\nmetadata:\n  opencode/autoinvoke: nope\n---\nbody\n")
        self.assertTrue(any("must be true or false" in e for e in self.check()))


class OpencodeViewTest(unittest.TestCase):
    """--opencode: OpenCode's skill.list must match what the files declare."""

    def setUp(self):
        self.root = Path(tempfile.mkdtemp())
        write(self.root, "gfn-code/SKILL.md",
              "---\nname: gfn-code\ndescription: Use when changing code\n---\nbody\n")
        write(self.root, "gfn-hidden/SKILL.md",
              "---\nname: gfn-hidden\ndescription: Use when asked\nmetadata:\n"
              "  opencode/autoinvoke: false\n---\nhidden body\n")

    def tearDown(self):
        shutil.rmtree(self.root)

    def registered(self):
        return [
            {"id": "opencode", "name": "OpenCode", "path": "/x/opencode/SKILL.md", "content": "c"},
            {"id": "gfn-code", "name": "gfn-code", "description": "Use when changing code",
             "path": "/pkg/gfn-code/SKILL.md", "content": "body"},
            {"id": "gfn-hidden", "name": "gfn-hidden", "description": "Use when asked",
             "autoinvoke": False, "path": "/pkg/gfn-hidden/SKILL.md", "content": "hidden body\n"},
        ]

    def check(self, registered):
        return check_skills.opencode_errors(self.root, registered)

    def test_matching_view(self):
        self.assertEqual(self.check(self.registered()), [])

    def test_missing_skill(self):
        errors = self.check([s for s in self.registered() if s["id"] != "gfn-code"])
        self.assertEqual(errors, ["opencode: 'gfn-code' registered 0 times, expected once"])

    def test_duplicate_skill(self):
        reg = self.registered()
        self.assertTrue(any("registered 2 times" in e for e in self.check(reg + [reg[1]])))

    def test_unknown_skill(self):
        reg = self.registered() + [{"id": "gfn-ghost", "path": "/pkg/gfn-ghost/SKILL.md"}]
        self.assertTrue(any("'gfn-ghost'" in e for e in self.check(reg)))

    def write_flags(self, flags):
        write(self.root, "gfn-code/SKILL.md",
              f"---\nname: gfn-code\ndescription: Use when changing code\n{flags}---\nbody\n")

    def with_autoinvoke(self, value):
        reg = self.registered()
        if value is None:
            reg[1].pop("autoinvoke", None)
        else:
            reg[1]["autoinvoke"] = value
        return reg

    def test_disable_model_invocation_registers_autoinvoke_false(self):
        # the loader's fallback when metadata has no opencode/autoinvoke
        self.write_flags("disable-model-invocation: true\n")
        self.assertEqual(self.check(self.with_autoinvoke(False)), [])
        self.assertTrue(any("gfn-code autoinvoke is None, file says False" in e
                            for e in self.check(self.with_autoinvoke(None))))

    def test_disable_model_invocation_coerced_like_the_loader(self):
        self.write_flags('disable-model-invocation: "yes"\n')
        self.assertEqual(self.check(self.with_autoinvoke(False)), [])
        self.write_flags("disable-model-invocation: off\n")
        self.assertEqual(self.check(self.with_autoinvoke(None)), [])

    def test_metadata_autoinvoke_wins_over_disable_model_invocation(self):
        self.write_flags("disable-model-invocation: true\nmetadata:\n  opencode/autoinvoke: true\n")
        self.assertEqual(self.check(self.with_autoinvoke(True)), [])

    def test_field_mismatches(self):
        reg = self.registered()
        reg[1]["description"] = "other"
        reg[2].pop("autoinvoke")
        reg[2]["content"] = "stale"
        reg[1]["path"] = "/pkg/elsewhere/SKILL.md"
        errors = self.check(reg)
        self.assertTrue(any("gfn-code description" in e for e in errors))
        self.assertTrue(any("gfn-hidden autoinvoke is None, file says False" in e for e in errors))
        self.assertTrue(any("gfn-hidden content differs" in e for e in errors))
        self.assertTrue(any("gfn-code path" in e for e in errors))


if __name__ == "__main__":
    unittest.main()
