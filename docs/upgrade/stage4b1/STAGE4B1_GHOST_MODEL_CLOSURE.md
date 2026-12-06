# Ghost Model Closure

The original standalone ghost model reproduced a Yosys preparation failure: a `$check` cell with `TRG_WIDTH > 1` was unsupported by `async2sync`. The repaired harness uses synchronous observation and the production DUT directly. It elaborated at 8/16/32 and passed depth-40 BMC. It is not yet proven by k-induction.
