# Contributing to Hardware Validator

First off, thank you for considering contributing to Hardware Validator! 🎉

The following is a set of guidelines for contributing to this project. These are mostly guidelines, not rules. Use your best judgment, and feel free to propose changes to this document in a pull request.

## Code of Conduct

This project and everyone participating in it is governed by common sense and mutual respect. By participating, you are expected to uphold this code. 

**TL;DR:** Be kind, be professional, be constructive.

## How Can I Contribute?

### Reporting Bugs

**Before submitting a bug report:**
- Check if the issue already exists in [GitHub Issues](https://github.com/rokoter/hw-validator/issues)
- Verify the issue on the latest version
- Collect relevant information (system details, test logs, screenshots)

**How to submit a good bug report:**

Use the bug report template and include:
- **Description:** Clear description of the issue
- **Steps to Reproduce:** Detailed steps to recreate the problem
- **Expected Behavior:** What you expected to happen
- **Actual Behavior:** What actually happened
- **System Information:**
  - Hardware: Make/model being tested
  - OS: Live USB distro and version
  - Tool Version: hw-validator version
- **Logs:** Relevant log excerpts or full logs
- **Screenshots:** If applicable

### Suggesting Features

**Before submitting a feature request:**
- Check if it's already suggested in Issues or Discussions
- Consider if it aligns with project goals
- Think about implementation feasibility

**How to submit a feature request:**

Use the feature request template and include:
- **Use Case:** Why is this feature needed?
- **Proposed Solution:** How should it work?
- **Alternatives:** Other approaches you've considered
- **Additional Context:** Examples, mockups, references

### Testing New Hardware

**We need your help testing on different systems!**

If you've tested hw-validator on hardware not listed in compatibility:

1. Run the full test suite
2. Document the results
3. Note any issues or modifications needed
4. Submit a compatibility report (template in `/docs/compatibility-report-template.md`)

**Especially Wanted:**
- Dell Precision workstations
- Lenovo ThinkStation
- Different CPU generations (Haswell, Coffee Lake, etc.)
- AMD Ryzen/EPYC systems
- Non-workstation hardware (servers, desktops)

### Pull Requests

**Before creating a PR:**

1. **Discuss first** - For major changes, open an issue first
2. **Fork the repo** - Work in your own fork
3. **Create a branch** - Use descriptive branch names:
   - `feature/add-dell-t3620-support`
   - `bugfix/fix-ecc-detection`
   - `docs/improve-quickstart`
4. **Make changes** - Follow the coding standards below
5. **Test thoroughly** - Test on actual hardware if possible
6. **Update docs** - Keep README/CHANGELOG current
7. **Commit properly** - Clear, descriptive commit messages

**PR Checklist:**

- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex logic
- [ ] Documentation updated
- [ ] No new warnings generated
- [ ] Tested on target hardware (or explained why not)
- [ ] CHANGELOG.md updated

## Development Guidelines

### Coding Standards

**Bash Scripts:**

- Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- Use `#!/bin/bash` shebang
- Enable error handling: `set -e` for critical scripts
- Check exit codes explicitly for important commands
- Quote variables: `"$variable"` not `$variable`
- Use meaningful variable names: `SSD_DEVICE` not `d1`
- Add comments explaining *why*, not *what*

**Example:**
```bash
#!/bin/bash
# CPU detection script for hardware validation

set -e  # Exit on error

# Get CPU model (Intel/AMD detection needed for later tests)
CPU_MODEL=$(lscpu | grep "Model name" | cut -d: -f2 | xargs)

if [[ -z "$CPU_MODEL" ]]; then
    echo "Error: Could not detect CPU model" >&2
    exit 1
fi

echo "Detected CPU: $CPU_MODEL"
```

**Python Scripts (if added):**

- Follow [PEP 8](https://www.python.org/dev/peps/pep-0008/)
- Use type hints where beneficial
- Write docstrings for functions
- Keep functions focused and testable

### Testing

**Manual Testing:**

1. Test on actual target hardware
2. Test all modified scripts individually
3. Run full test suite (`00-run-all-tests.sh`)
4. Verify report generation works
5. Test edge cases (missing hardware, errors, etc.)

**Documentation Testing:**

1. Verify instructions work for newcomers
2. Check all links work
3. Ensure examples are copy-paste ready
4. Test on fresh Live USB environment

### Documentation

**README Updates:**

- Keep succinct and scannable
- Update version numbers
- Add new hardware to compatibility list
- Update roadmap if relevant

**Code Comments:**

- Explain complex logic
- Document workarounds and their reasons
- Add TODOs for known issues
- Include relevant hardware-specific notes

**CHANGELOG:**

- Follow [Keep a Changelog](https://keepachangelog.com/) format
- Add entry for every PR merged
- Use semantic versioning
- Group changes logically (Added/Changed/Fixed/Removed)

## Git Commit Messages

**Format:**
```
<type>: <subject>

<body>

<footer>
```

**Types:**
- `feat:` New feature
- `fix:` Bug fix
- `docs:` Documentation only
- `style:` Code style (formatting, no logic change)
- `refactor:` Code restructuring
- `test:` Adding/updating tests
- `chore:` Maintenance tasks

**Examples:**

Good:
```
feat: add Dell Precision T3620 support

- Add detection for Dell-specific BIOS
- Include T3620 network controller IDs
- Update compatibility list

Closes #42
```

```
fix: correct ECC error count calculation

The previous implementation didn't account for memory
controller reset between tests, causing false positives.

Fixes #38
```

Bad:
```
update stuff
```

```
fix bug
```

## Project Structure

```
hw-validator/
├── README.md              # Main project README
├── LICENSE                # MIT License
├── CHANGELOG.md           # Version history
├── CONTRIBUTING.md        # This file
├── .gitignore            # Git ignore rules
│
├── z240-validator/        # HP Z240 tool
│   ├── README.md         # Tool-specific README
│   ├── QUICKSTART.md     # Quick start guide
│   ├── 00-run-all-tests.sh    # Master script
│   ├── 01-*.sh           # Individual test scripts
│   ├── 02-*.sh
│   └── ...
│
├── docs/                  # Additional documentation
│   ├── compatibility/    # Hardware compatibility reports
│   ├── examples/         # Example outputs
│   └── guides/           # Extended guides
│
└── (future tools)        # Additional validators
```

## Release Process

**For Maintainers:**

1. Update version in relevant files
2. Update CHANGELOG.md
3. Create git tag: `git tag -a v1.x.x -m "Release v1.x.x"`
4. Push tag: `git push origin v1.x.x`
5. Create GitHub Release with notes
6. Build release archive
7. Announce on discussions

## Questions?

- **General questions:** [GitHub Discussions](https://github.com/rokoter/hw-validator/discussions)
- **Bug reports:** [GitHub Issues](https://github.com/rokoter/hw-validator/issues)
- **Email:** hardware-validator@rokoter.nl

## Recognition

Contributors will be:
- Listed in README.md (if desired)
- Mentioned in CHANGELOG.md
- Credited in release notes
- Thanked profusely! 🙏

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

**Thank you for contributing to Hardware Validator!** 🔧❤️

Every contribution, no matter how small, helps make hardware testing more accessible and reliable for everyone.
