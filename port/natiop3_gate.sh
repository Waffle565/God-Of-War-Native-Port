cd "/c/Users/lovas/Claude/God Of War"
GOW_SND_LIBSDLOG={zone}/snd.trace GOW_AUDIO_RAW={zone}/mix.raw python -I tools/zones.py --exe "/c/Users/lovas/Claude/God Of War/ext/PS2Recomp-kl-natiop2/out/build-pc/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe" --slots 0,1,2,3,4 --silent --out "C:/Users/lovas/Claude/God Of War/port/natiop3/gate-native" > port/natiop3/gate-native.log 2>&1
GOW_NATIVE_SMPD=0 GOW_SMPD_SHADOW=1 GOW_SND_LIBSDLOG={zone}/snd.trace GOW_AUDIO_RAW={zone}/mix.raw python -I tools/zones.py --exe "/c/Users/lovas/Claude/God Of War/ext/PS2Recomp-kl-natiop2/out/build-pc/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe" --slots 0,1,2,3,4 --silent --out "C:/Users/lovas/Claude/God Of War/port/natiop3/gate-shadow" > port/natiop3/gate-shadow.log 2>&1
echo done
