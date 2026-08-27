SKILL_NAME := jetpanel
VERSION := $(shell cat VERSION)
ZIP_NAME := $(SKILL_NAME)-skill-v$(VERSION).zip

.PHONY: package clean test release

# Packaged content comes from git, never from the working tree. `cp -r` does not
# honour .gitignore, so an ignored file living under skill/ would ship in the
# release zip — which is how nd-justice-profiles.md reached v1.0.1 through
# v1.0.3. git archive can only emit committed, tracked paths, so an untracked or
# ignored file cannot leak no matter what is sitting on disk. The tradeoff is
# that packaging reflects HEAD: commit before you release.
package: clean
	mkdir -p $(SKILL_NAME)-skill
	git archive HEAD skill | tar x -C $(SKILL_NAME)-skill --strip-components=1
	git archive HEAD install.py README.md VERSION | tar x -C $(SKILL_NAME)-skill
	zip -r $(ZIP_NAME) $(SKILL_NAME)-skill/ -x '*.DS_Store'
	rm -rf $(SKILL_NAME)-skill

clean:
	rm -f $(SKILL_NAME)-skill*.zip

release: package
	gh release create v$(VERSION) $(ZIP_NAME) --title "v$(VERSION)" --generate-notes \
		|| gh release upload v$(VERSION) $(ZIP_NAME) --clobber

test:
	@echo "Validating skill structure..."
	@test -f skill/SKILL.md || (echo "FAIL: skill/SKILL.md missing" && exit 1)
	@test -d skill/references || (echo "FAIL: skill/references/ missing" && exit 1)
	@test -f skill/references/panel-roster.md || (echo "FAIL: skill/references/panel-roster.md missing" && exit 1)
	@test -f install.py || (echo "FAIL: install.py missing" && exit 1)
	@test -f README.md || (echo "FAIL: README.md missing" && exit 1)
	@test -f VERSION || (echo "FAIL: VERSION missing" && exit 1)
	@echo "All checks passed."
