import json,sys,unittest
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'python'))
from reference_sdc import primary_ids,feasible_range,audit,demo_selection
DATA=json.loads((ROOT/'config'/'synthetic_counts.json').read_text())
class ReferenceTests(unittest.TestCase):
 def test_primary_threshold_excludes_zero_and_five(self):
  self.assertEqual(primary_ids([{'id':'z','value':0},{'id':'a','value':4},{'id':'b','value':5}],5),{'a'})
 def test_primary_alone_reconstructable(self):
  p=primary_ids(DATA['cells']); self.assertEqual(p,{'A_Y'})
  self.assertEqual(feasible_range(DATA['cells'],DATA['equations'],p,'A_Y'),(2,2))
 def test_complementary_demo_not_release_approved(self):
  r=demo_selection(**DATA)
  self.assertTrue(len(r['complementary'])>=1)
  self.assertEqual(r['audit_risks'],[])
  self.assertFalse(r['public_release_authorized'])
 def test_invalid_threshold(self):
  with self.assertRaises(ValueError):primary_ids([],0)
if __name__=='__main__':unittest.main()
