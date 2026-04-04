NAME := example
TOP := iceblink40_example
PACKAGE := qn84
PCF := resource/basic.pcf
ICEBURN := ~/miniforge3/envs/ice_blink/bin/iCEburn

SRC := src/$(NAME).v resource/adept_io.v

.PHONY: all program test clean 

all: build/$(NAME).bin

build:
	mkdir -p build

build/$(NAME).json: build $(SRC)
	yosys -p 'synth_ice40 -top $(TOP) -json build/$(NAME).json' $(SRC)

build/$(NAME).asc: build build/$(NAME).json $(PCF)
	nextpnr-ice40 --lp1k --package $(PACKAGE) --json build/$(NAME).json --pcf $(PCF) --asc build/$(NAME).asc

build/$(NAME).bin: build build/$(NAME).asc
	icepack build/$(NAME).asc build/$(NAME).bin

program: build build/$(NAME).bin
	$(ICEBURN) -ew build/$(NAME).bin

test: build $(SRC)
	iverilog -o build/$(NAME).vvp $(SRC)

clean:
	rm -f build/*
