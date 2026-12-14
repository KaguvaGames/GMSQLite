"""Run after every extgen run (tools/mac/extgen.sh does): src/core/sq_files.cpp reads included files from the APK and needs the Java VM, which the generated code keeps to itself."""
import pathlib

p = pathlib.Path(__file__).resolve().parents[1] / 'source/GMSQLite_gml/extensions/GMSQLite/source/code_gen/android/GMSQLiteInternal_jni.cpp'
t = p.read_text(encoding='utf-8')
old = 'static JavaVM* g_vm = nullptr;\n'
if 'gmsqliteJavaVm' not in t:
    if t.count(old) != 1:
        raise SystemExit('extgen changed the code this patches')
    p.write_text(t.replace(old, old + 'JavaVM* gmsqliteJavaVm() { return g_vm; } // tools/patch_android_vm.py\n'), encoding='utf-8', newline='\n')
    print('patched:', p.name)
