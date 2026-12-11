.PHONY: all golden diamond clean

all: golden diamond

golden:
	bash scripts/build-iso.sh golden

diamond:
	bash scripts/build-iso.sh diamond

clean:
	rm -rf build
