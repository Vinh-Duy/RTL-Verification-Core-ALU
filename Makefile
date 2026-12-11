PYTHON ?= python3
SEED ?= 2026
COUNT ?= 1000
TIMEOUT ?= 120
FORMAL_TIMEOUT ?= 60
FORMAL_REPEAT ?= 1
RUN = $(PYTHON) -m verification.run --seed $(SEED) --count $(COUNT) --timeout $(TIMEOUT)

.PHONY: lint test test-random coverage regression mutation exhaustive waveform formal formal-mutation clean unit examples advanced sequential scoreboard synthesis-core synthesis-eval eval-iter-mul formal-iter-mul
lint:
	$(RUN) --mode lint --output results/lint-run
unit:
	$(PYTHON) -m unittest discover -s tests -v
test: unit
	$(RUN) --mode directed --output results/directed
	$(RUN) --mode examples --output results/examples
test-random:
	$(RUN) --mode random --output results/random
coverage:
	$(RUN) --mode coverage --output results/coverage
regression: unit
	$(RUN) --mode regression --output results/regression
mutation:
	$(RUN) --mode mutation --output results/mutation
exhaustive:
	$(RUN) --mode exhaustive --output results/exhaustive
waveform:
	$(RUN) --mode directed --output results/waveform --wave
formal:
	$(PYTHON) formal/run_formal.py
formal-mutation:
	$(PYTHON) formal/mutation_audit.py --timeout $(FORMAL_TIMEOUT) --repeat $(FORMAL_REPEAT)
advanced:
	$(PYTHON) scripts/run_advanced.py --seed $(SEED) --count $(COUNT)
sequential:
	$(PYTHON) scripts/run_sequential.py --width 8 --count $(COUNT) --seed $(SEED)
	$(PYTHON) scripts/run_sequential.py --width 16 --count $(COUNT) --seed $(SEED)
	$(PYTHON) scripts/run_sequential.py --width 32 --count $(COUNT) --seed $(SEED)
scoreboard:
	$(PYTHON) scripts/run_scoreboard.py --seed $(SEED)
synthesis-core:
	@mkdir -p results/advanced
	@for w in 8 16 32; do \
		yosys -Q -T -p "read_verilog -sv rtl/alu_parametric.sv; chparam -set WIDTH $$$$w alu_parametric; hierarchy -top alu_parametric; proc; opt; stat" > results/advanced/synthesis_parametric_w$$w.log 2>&1 || exit $$?; \
	done
synthesis-eval:
	$(PYTHON) scripts/run_synthesis_eval.py --widths 8,16,32
eval-iter-mul:
	$(PYTHON) scripts/eval_iter_mul.py --widths 8,16,32 --seed $(SEED)
formal-iter-mul:
	$(PYTHON) formal/prove_iter_mul.py --widths 8,16,32
examples:
	$(RUN) --mode examples --output results/examples
clean:
	$(PYTHON) -c "import shutil; from pathlib import Path; [shutil.rmtree(p) for p in (Path('build'), Path('results')) if p.exists()]"
