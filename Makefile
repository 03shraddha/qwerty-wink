qwerty-wink: qwerty-wink.m
	clang -O2 -Wall -fobjc-arc -framework Foundation $< -o $@

clean:
	rm -f qwerty-wink

.PHONY: clean
