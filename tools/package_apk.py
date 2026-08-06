"""把 base.apk 与 classes.dex 合并为最终 APK（纯标准库）。

用法: python tools/package_apk.py <build_dir> <输出.apk>
"""
import sys
import zipfile


def main():
    build_dir, out_apk = sys.argv[1], sys.argv[2]
    with zipfile.ZipFile(out_apk, "w", zipfile.ZIP_DEFLATED) as z:
        with zipfile.ZipFile(build_dir + "/base.apk") as base:
            for info in base.infolist():
                z.writestr(info, base.read(info.filename))
        z.write(build_dir + "/dex/classes.dex", "classes.dex")
    print("packed:", out_apk)


if __name__ == "__main__":
    main()
