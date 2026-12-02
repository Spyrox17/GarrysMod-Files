import sys,lupa.luajit21 as lj
l=lj.LuaRuntime(unpack_returned_tuples=True)
l.execute("CT=0 arg={}")
try:
    l.execute('dofile("%s")'%sys.argv[1])
except Exception as e: print("ERR",e)
