.PHONY: test build demo grafico clean

test:
	sh tools/build.sh testes
	./build/testes

build:
	sh tools/build.sh app

demo:
	./bin/ara356 demo

grafico:
	sh tools/build.sh grafico
	./build/gerar_svg

clean:
	rm -rf build
