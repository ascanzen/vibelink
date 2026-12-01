PYTHON ?= python3
REMOTE ?= origin
BRANCH ?= main
METADATA := latest.json
VERSION := $(shell $(PYTHON) -c 'import json; print(json.load(open("$(METADATA)"))["version"])')
BUILD := $(shell $(PYTHON) -c 'import json; print(json.load(open("$(METADATA)"))["build"])')
DMG := $(shell $(PYTHON) -c 'import json; print(json.load(open("$(METADATA)"))["path"])')
SHA256 := $(shell $(PYTHON) -c 'import json; print(json.load(open("$(METADATA)"))["sha256"])')
SHA_FILE := $(DMG:.dmg=.sha256)
TAG := v$(VERSION)-build$(BUILD)
# Bypass the unavailable local Clash proxy only when 127.0.0.1:7890 is closed.
PROXY_BYPASS := $(shell /usr/bin/nc -z 127.0.0.1 7890 >/dev/null 2>&1 || printf -- '-c http.proxy= -c https.proxy=')
GIT := git $(PROXY_BYPASS)

define VERIFY_SCRIPT
import json
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlparse, unquote

root = Path('.')
index = json.loads((root / 'latest.json').read_text())
manifest_path = root / index['manifestPath']
manifest = json.loads(manifest_path.read_text())
assert Path(index['path']).name == index['fileName']
for key in ('version', 'byteCount', 'sha256'):
    assert index[key] == manifest[key], key

class LinkParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
    def handle_starttag(self, tag, attrs):
        for key, value in attrs:
            if key in ('href', 'src') and value:
                self.links.append(value)

for html_file in (root / 'index.html', root / 'en/index.html', root / 'ja/index.html'):
    parser = LinkParser()
    parser.feed(html_file.read_text())
    for link in parser.links:
        parsed = urlparse(link)
        if parsed.scheme or parsed.netloc:
            continue
        target = (html_file.parent / unquote(parsed.path)).resolve()
        assert target.exists(), f'missing {link} from {html_file}'

print('Verified VibeLink Agent {} build {}'.format(index['version'], index['build']))
endef
export VERIFY_SCRIPT

.PHONY: help verify checksum commit tag push publish release serve clean

help:
	@echo 'make verify   - verify metadata, checksum and local HTML links'
	@echo 'make publish  - verify, commit changes, tag, push branch and tag to GitHub'
	@echo 'make serve    - preview the download site locally at http://127.0.0.1:8000'
	@echo 'make clean    - remove .DS_Store files'

verify: checksum
	@$(PYTHON) -c "$$VERIFY_SCRIPT"

checksum:
	@test -f "$(DMG)"
	@ACTUAL=$$(shasum -a 256 "$(DMG)" | cut -d ' ' -f 1); \
	test "$$ACTUAL" = "$(SHA256)"; \
	(cd "$(dir $(DMG))" && shasum -a 256 "$(notdir $(DMG))" > "$(notdir $(SHA_FILE))"); \
	echo "Checksum verified: $(SHA256)"

commit:
	@if ! git diff --quiet || ! git diff --cached --quiet; then \
		git add -A; \
		git commit -m "release: publish VibeLink Agent $(VERSION) build $(BUILD)"; \
	else \
		echo 'No changes to commit'; \
	fi

tag:
	@if git rev-parse --quiet --verify "refs/tags/$(TAG)" >/dev/null; then \
		echo "Tag $(TAG) already exists"; \
	else \
		git tag -a "$(TAG)" -m "VibeLink Agent $(VERSION) build $(BUILD)"; \
	fi

push:
	$(GIT) push $(REMOTE) $(BRANCH)
	$(GIT) push $(REMOTE) $(TAG)

publish:
	@$(MAKE) verify
	@$(MAKE) commit
	@$(MAKE) tag
	@$(MAKE) push
	@echo "Published $(TAG) to $(REMOTE)"

release: publish

serve:
	$(PYTHON) -m http.server 8000

clean:
	find . -name .DS_Store -delete
