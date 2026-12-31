VERSION ?= 1.0.0
CFLAGS ?= -O2 -Wall -Wextra

.PHONY: all release deb zip
all: popcat

popcat: main.c
	$(CC) $(CPPFLAGS) $(CFLAGS) $< $(LDFLAGS) -o $@

release deb zip:
	sh packaging/build.sh $@ "$(VERSION)"
