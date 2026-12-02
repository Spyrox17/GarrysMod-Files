from lupa.luajit21 import LuaRuntime
import sys
chip=open('/tmp/mw3/thor/loader.lua').read()
def run(realm):
    L=LuaRuntime(unpack_returned_tuples=True)
    L.execute('SERVER=%s CLIENT=%s'%('true' if realm=='S' else 'nil','true' if realm=='C' else 'nil'))
    L.execute('''
    _t=0
    timer={curtime=function() return _t end, create=function(n,i,r,f) _timers=_timers or {} _timers[n]=f end, remove=function(n) if _timers then _timers[n]=nil end end}
    hook={add=function(e,n,f) _hooks=_hooks or {} _hooks[n]=f end, remove=function(e,n) _hooks[n]=nil end}
    os.time=os.time
    http={canRequest=function() return true end, get=function(url,ok,bad) _reqs=_reqs or {} table.insert(_reqs,url)
       local body
       if url:find("latest.txt") then body="thor_rev9_abcd\\n" else body=string.rep("print('BODY RAN')\\n",100) end
       ok(body,#body,{},200) end}
    hasPermission=function() return true end
    setupPermissionRequest=function() end
    owner=function() return {isValid=function() return true end} end
    net={start=function(n) _net=_net or {} table.insert(_net,n) end, writeString=function(s) end, send=function() end, receive=function(n,f) _recv=_recv or {} _recv[n]=f end, readString=function() return "thor_rev9_abcd" end}
    ''')
    L.execute(chip)
    L.execute('''for i=1,20 do _t=_t+1 if _timers and _timers.thorldr_ping then _timers.thorldr_ping() end
       if _recv and _recv.thorldr_go and not _gone and _net and #_net>0 then end
       if _hooks and _hooks.thorloader then _hooks.thorloader() end end''')
    return L
L=run('S'); print('S reqs',list(L.eval('_reqs').values()), 'net', list(L.eval('_net').values()))
C=run('C')
C.execute('_recv.thorldr_go() for i=1,10 do _t=_t+1 if _hooks and _hooks.thorloader then _hooks.thorloader() end end')
print('C reqs',list(C.eval('_reqs').values()), 'net', list(C.eval('_net').values()))
