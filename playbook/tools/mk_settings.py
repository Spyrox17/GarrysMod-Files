import sys,re
def gen(full):
    L=full.split('\n')
    # drop the two header lines
    assert L[0].startswith('--@name') and L[1].startswith('--@author')
    L=L[2:]
    s='\n'.join(L)
    # test weapons and the two weapon kinds live in the body already
    a=s.index('-- lab weapons switched on for testing'); b=s.index('-- weapon kinds being tried out')
    s=s[:a]+s[b:]
    a=s.index('-- laser: an instant beam'); b=s.index('\n}\n',s.index('WeaponKinds.pulse = {'))+4
    s=s[:a]+s[b:]
    # cut where the downloaded part starts
    k=s.index('\nTextureURL = ')
    return s[:k].rstrip('\n')+'\n'
if __name__=='__main__':
    full=open(sys.argv[1]).read()
    out=gen(full)
    open(sys.argv[2],'w',newline='\n').write(out)
