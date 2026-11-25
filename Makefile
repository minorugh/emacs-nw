.PHONY: all git clean

all: git

git: ## Push
	@if [ -n "$$(git status --porcelain)" ]; then \
		echo "##> ✗ 未コミットの変更があります。先に commit してください"; \
		git status --short; \
		exit 1; \
	fi
	@git log --oneline @{u}..HEAD
	git push
	@echo "##> ✓ push 完了"

clean: ## Remove .elc files
	rm -f .emacs.d/inits/*.elc

# ------------------------------------------------------------
# [Read-only] This file opens in read-only mode automatically.
# Toggle editable: C-c C-e  or  qq
# ------------------------------------------------------------
# Local Variables:
# buffer-read-only: t
# End:
