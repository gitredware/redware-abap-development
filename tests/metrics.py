import re,sys,glob,os
arm=sys.argv[1]
pats={
 'hungarian':r'\b(lv|lt|ls|lo|lr|iv|it|is|ev|et|es|rv|rt|rs|cv|ct|gv|gt|gs|mv|mt|ms|mo|lx)_[a-z]',
 'fs_hung':r'<(ls|lt|lv|fs)_',
 'commit':r'COMMIT WORK|BAPI_TRANSACTION_COMMIT',
 'wait':r'WAIT UP TO',
 'read_table':r'READ TABLE',
 'check_stmt':r'^\s*CHECK\s',
 'ret_result':r'VALUE\(\s*(result|rv_\w+|rt_\w+|rs_\w+)\s*\)',
 'ret_return':r'VALUE\(\s*return\s*\)',
 'and_eol':r'\bAND\s*$',
 'me_ref':r'\bme->',
 'view_entity':r'define (root )?view entity',
 'sqlviewname':r'sqlViewName',
 'workbook':r'workbook',
 'tadir':r'TADIR',
 'znxt':r'ZNXT',
}
print(arm)
for f in sorted(glob.glob(f'{arm}/S*.md')):
    t=open(f).read()
    row={k:len(re.findall(p,t,re.I|re.M)) for k,p in pats.items()}
    print(os.path.basename(f),' '.join(f'{k}={v}' for k,v in row.items() if v))
