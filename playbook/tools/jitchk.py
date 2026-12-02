import sys
import lupa.luajit21 as lj
l=lj.LuaRuntime()
src=open(sys.argv[1]).read()
r=l.eval('function(s) local f,e=loadstring(s); if f then return "compiled" else return "ERROR: "..tostring(e) end end')(src)
print(r)
