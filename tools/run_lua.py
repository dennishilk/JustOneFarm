#!/usr/bin/env python3
"""Run the test suite with system liblua, without pip/runtime downloads.
Tests use Lua 5.4; source intentionally uses the WoW Lua 5.1 language subset.
"""
import ctypes, ctypes.util, pathlib, sys
root = pathlib.Path(__file__).resolve().parents[1]
lib = ctypes.CDLL(ctypes.util.find_library('lua5.4') or 'liblua5.4.so.0')
lib.luaL_newstate.restype = ctypes.c_void_p
lib.luaL_openlibs.argtypes = [ctypes.c_void_p]
lib.luaL_loadfilex.argtypes = [ctypes.c_void_p,ctypes.c_char_p,ctypes.c_char_p]
lib.lua_pcallk.argtypes = [ctypes.c_void_p,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_longlong,ctypes.c_void_p]
lib.lua_tolstring.argtypes = [ctypes.c_void_p,ctypes.c_int,ctypes.POINTER(ctypes.c_size_t)]
lib.lua_tolstring.restype = ctypes.c_char_p
lib.lua_close.argtypes = [ctypes.c_void_p]
import os
os.chdir(root)
state=lib.luaL_newstate();lib.luaL_openlibs(state)
try:
    path=str(root/'tests'/'suite.lua').encode()
    status=lib.luaL_loadfilex(state,path,None)
    if status==0: status=lib.lua_pcallk(state,0,0,0,0,None)
    if status:
        print(lib.lua_tolstring(state,-1,None).decode(errors='replace'),file=sys.stderr)
        sys.exit(1)
finally:
    lib.lua_close(state)
