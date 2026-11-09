ifeq ($(OS),Windows_NT)
	TXT_TARGET=tools/text2data.exe
	NSF_TARGET=tools/nsf2data.exe
else
	TXT_TARGET=tools/text2data
	NSF_TARGET=tools/nsf2data
endif

TARGET=bin/HonkeyPong-Deluxe.nes

LIBKONG=../libKong

EMULATOR=mesen

SOURCES=$(LIBKONG)/ZeroPage/MainZP.asm \
		$(LIBKONG)/KongSetup.asm \
		$(LIBKONG)/KongMacros.asm \
		$(LIBKONG)/Mappers/KongMMC3.asm \
		$(LIBKONG)/Video/KongPPU.asm \
		$(LIBKONG)/Video/KongRender.asm \
		$(LIBKONG)/Video/KongText.asm \
		$(LIBKONG)/Input/KongInput.asm \
		$(wildcard src/*.asm) \
		src/HonkeyPong-Deluxe-PRG.oph \
		src/HonkeyPong-Deluxe-CHR.oph \
		$(MAIN_SRC) \
		$(MUSIC_ASM) \
		$(SOUND_ASM) \
		$(GRAPHICS)

GRAPHICS=$(shell find res/chr res/nam res/pal -type f)

MUSIC_SRC=res/snd/Soundtrack.txt

MUSIC_ASM=res/snd/Soundtrack.oph

SOUND_SRC=res/snd/Sounds.nsf

SOUND_ASM=res/snd/Sounds.oph

TXT_SRC=src/text2data.cpp

NSF_SRC=src/nsf2data.cpp

MAIN_SRC=HonkeyPong-Deluxe_iNES.oph

SRC_MAP=HonkeyPong-Deluxe_Debug.map

BINARIES=$(SRC_MAP) \
		$(TARGET) \
		$(TARGET).PRG \
		$(TARGET).CHR \
		$(TARGET).PRG.bin \
		$(TARGET).CHR.bin

CXX=g++

all: soundtools sound rom

rom: $(TARGET)

$(TARGET): $(SOURCES)
	@echo Assembling iNES ROM...
	@mkdir -p bin
	@ophis -o $@ $(MAIN_SRC)

debugrom: $(SOURCES)
	@echo Assembling iNES ROM with debug info...
	@mkdir -p bin
	@ophis -o $(TARGET) $(MAIN_SRC) -m $(SRC_MAP)

debug: debugrom
	@echo Loading debugger...
	@$(EMULATOR) $(TARGET)

soundtools: $(TXT_SRC) $(NSF_SRC)
	@echo Building text2data...
	@$(CXX) -o $(TXT_TARGET) $(TXT_SRC)
	@echo Building nsf2data...
	@$(CXX) -o $(NSF_TARGET) $(NSF_SRC)

.PHONY: sound
sound: $(MUSIC_SRC)
	@echo Generating music data...
	@$(TXT_TARGET) $(MUSIC_SRC) -ophis -v
	@echo Generating sound data...
	@$(NSF_TARGET) $(SOUND_SRC) -ophis

.PHONY: clean-sound
clean-sound:
	@echo Cleaning music...
	@rm -f $(MUSIC_ASM)
	@echo Cleaning sound...
	@rm -f $(SOUND_ASM)

.PHONY: clean-soundtools
clean-soundtools:
	@echo Cleaning sound tools...
	@rm -f $(TXT_TARGET) $(NSF_TARGET)

.PHONY: cartridge
cartridge: rom
	@echo Preparing cartridge ROMs...
	@python3 tools/nesprep.py $(TARGET) -splitPRG -splitCHR -quiet

.PHONY: cartridge-3m
cartridge-3m: rom
	@echo Preparing MMC3 3 Megabit cartridge ROMs...
	@python3 tools/nesprep.py $(TARGET) -inflatePRG=2 -inflateCHR=1 -quiet

.PHONY: cartridge-4m
cartridge-4m: rom
	@echo Preparing MMC3 4 Megabit cartridge ROMs...
	@python3 tools/nesprep.py $(TARGET) -inflatePRG=2 -inflateCHR=1 -quiet

.PHONY: cartridge-6m
cartridge-6m: rom
	@echo Preparing MMC3 6 Megabit cartridge ROMs...
	@python3 tools/nesprep.py $(TARGET) -inflatePRG=4 -inflateCHR=2 -quiet

.PHONY: test
test: rom
	@echo Loading emulator...
	@$(EMULATOR) $(TARGET)

.PHONY: clean
clean:
	@echo Cleaning ROM...
	@rm -f $(BINARIES)

.PHONY: clean-all
clean-all: clean clean-sound clean-soundtools