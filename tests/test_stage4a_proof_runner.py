import unittest
from formal.proof_runner import classify

class ProofRunnerClassifierTest(unittest.TestCase):
    def test_proven_induction(self):
        self.assertEqual(classify('successful proof by k-induction\nengine_0.basecase: Status returned\nengine_0.induction: Status returned\nDONE (PASS, rc=0)',0),'PROVEN')
    def test_bounded_pass(self):
        self.assertEqual(classify('Status: passed\nDONE (PASS, rc=0)',0),'BOUNDED_PASS')
    def test_counterexample(self):
        self.assertEqual(classify('Assert failed in dut\ncounterexample trace',1),'REACHABLE_COUNTEREXAMPLE')
    def test_error_without_exit_zero_is_tool_error(self):
        self.assertEqual(classify('engine did not produce status',1),'TOOL_ERROR')
    def test_conflicting_success_text_without_exit_zero(self):
        self.assertEqual(classify('DONE (PASS, rc=0)',1),'TOOL_ERROR')
    def test_induction_step_failure_is_not_reachable(self):
        self.assertEqual(classify('Temporal induction failed!\nAssert failed in dut',1,induction_status='fail'),'INDUCTION_STEP_FAILURE')
    def test_base_failure_reachable(self):
        self.assertEqual(classify('Assert failed in dut\ncounterexample trace',1,base_status='fail'),'REACHABLE_COUNTEREXAMPLE')
    def test_timeout(self):
        self.assertEqual(classify('timeout waiting for solver',124),'TIMEOUT')
    def test_stale_result(self):
        self.assertEqual(classify('DONE (PASS, rc=0)',0,stale=True),'UNKNOWN')

if __name__=='__main__':
    unittest.main()
