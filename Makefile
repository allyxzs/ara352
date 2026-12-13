FPC_HOME ?= $(HOME)/fpc
ifneq ($(wildcard $(FPC_HOME)/bin/fpc),)
FPC := $(FPC_HOME)/bin/fpc
FPCFLAGS := -Mobjfpc -Sh -Fu$(FPC_HOME)/lib/fpc/3.2.2/units/x86_64-linux/rtl -Fu"$(FPC_HOME)/lib/fpc/3.2.2/units/x86_64-linux/*" -Fusrc -FUbuild/units
else
FPC := fpc
FPCFLAGS := -Mobjfpc -Sh -Fusrc -FUbuild/units
endif

.PHONY: build test demo grafico clean

build: build/ara352

build/ara352: src/ara352.pas src/matrizes.pas src/simpletica.pas src/formato.pas src/json.pas src/svg.pas src/demo.pas src/web.pas src/cli.pas
	mkdir -p build/units
	$(FPC) $(FPCFLAGS) -obuild/ara352 src/ara352.pas

test: build
	mkdir -p build/units
	$(FPC) $(FPCFLAGS) -obuild/testes tests/testes.pas
	./build/testes

demo: build
	./bin/ara352 demo

grafico: build
	mkdir -p build/units
	$(FPC) $(FPCFLAGS) -obuild/gerar_svg tools/gerar_svg.pas
	./build/gerar_svg

clean:
	rm -rf build
