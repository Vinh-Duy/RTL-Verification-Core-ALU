#!/usr/bin/env python3
import argparse, hashlib, json, re, sys
from pathlib import Path

def sha256(path):
    h=hashlib.sha256()
    with open(path,'rb') as f:
        for chunk in iter(lambda:f.read(65536),b''): h.update(chunk)
    return h.hexdigest()

def validate(path, expected=None):
    p=Path(path)
    if not p.is_file(): return False, 'MISSING', None
    if expected is not None and (not isinstance(expected,str) or not re.fullmatch(r'[0-9a-fA-F]{64}',expected)): return False, 'MALFORMED_HASH', sha256(p)
    actual=sha256(p)
    if expected is not None and actual.lower()!=expected.lower(): return False, 'MISMATCH', actual
    return True, 'MATCH', actual

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--file',required=True); ap.add_argument('--expected'); ap.add_argument('--manifest')
    args=ap.argv if hasattr(ap,'argv') else None
    ns=ap.parse_args()
    if ns.manifest:
        m=json.loads(Path(ns.manifest).read_text())
        entries=m if isinstance(m,list) else m.get('files',{})
        bad=[]
        if isinstance(entries,dict):
            for rel,exp in entries.items():
                ok,status,actual=validate(rel,exp); print(f'{rel} {status} {actual or ""}')
                if not ok: bad.append(rel)
        else:
            for ent in entries:
                rel=ent['path']; exp=ent.get('sha256'); ok,status,actual=validate(rel,exp); print(f'{rel} {status} {actual or ""}')
                if not ok: bad.append(rel)
        return 1 if bad else 0
    ok,status,actual=validate(ns.file,ns.expected)
    print(f'{ns.file} {status} {actual or ""}')
    return 0 if ok else 1

if __name__=='__main__': sys.exit(main())
