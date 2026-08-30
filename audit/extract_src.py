import json, os, sys, re
infile, outdir = sys.argv[1], sys.argv[2]
d = json.load(open(infile))
r = d['result'][0]
sc = r['SourceCode']
os.makedirs(outdir, exist_ok=True)
meta = {k: r.get(k) for k in ['ContractName','CompilerVersion','OptimizationUsed','Runs','EVMVersion','ConstructorArguments','Implementation','Proxy','LicenseType']}
json.dump(meta, open(os.path.join(outdir,'_meta.json'),'w'), indent=2)
print("Name:", r['ContractName'], "| compiler:", r['CompilerVersion'], "| optruns:", r.get('Runs'), "| evm:", r.get('EVMVersion'))
if sc.startswith('{'):
    s = sc[1:-1] if sc.startswith('{{') else sc
    obj = json.loads(s)
    sources = obj.get('sources', obj)
    names=[]
    for path, v in sources.items():
        content = v['content'] if isinstance(v, dict) and 'content' in v else v
        safe = path.replace('/', '__')
        open(os.path.join(outdir, safe),'w').write(content)
        names.append((len(content), path))
    for l,p in sorted(names, reverse=True):
        print(f"{l:8d}  {p}")
    print("TOTAL FILES:", len(names))
else:
    open(os.path.join(outdir, (r['ContractName'] or 'flat')+'.sol'),'w').write(sc)
    print("single-file, len", len(sc))
