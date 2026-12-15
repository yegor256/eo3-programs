# SPDX-FileCopyrightText: Copyright (c) 2022-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

EO_VERSION=0.63.3
HOME_VERSION=0.63.6
EOC_VERSION=0.38.0

.PHONY: test link install clean all
.SHELLFLAGS := -e -o pipefail -c
.ONESHELL:
SHELL := bash
# Keep the existing --easy policy with the renamed EO property.
export MAVEN_ARGS += -Deo.lint.strict=false

EO = $(shell find eo3 -type f -name '*.eo')
JAR = .eoc/eoc.jar
PROGRAMS = $(shell find eo3 -mindepth 1 -maxdepth 1 -type d -exec basename {} \;)
EXITS = $(shell echo $(PROGRAMS) | awk '{for(i=1;i<=NF;i++) $$i=".exits/"$$i".txt"}1')
OPTS = --easy --no-color --batch --pin "$(EOC_VERSION)" --parser "$(EO_VERSION)" --home-tag "$(HOME_VERSION)"

all: .passed.txt $(EXITS)

test: .passed.txt

$(JAR): $(EO) Makefile
	eoc $(OPTS) link

.passed.txt: $(JAR)
	eoc $(OPTS) --alone test --heap=1G --stack=256M
	echo "$$?" > "$@"

.run/%: eo3/% $(JAR)
	java -Xmx1G -Xss256M -jar $(JAR) "eo3.$$(basename "$<").program"

.exits/%.txt: eo3/% $(JAR)
	mkdir -p .exits
	echo 'Jeff' | java -Xmx1G -Xss256M -jar $(JAR) "eo3.$$(basename "$<").program"
	echo "$$?" > "$@"

install:
	npm install --force -g "eolang@$(EOC_VERSION)"

clean:
	eoc clean
	git clean -fdX
