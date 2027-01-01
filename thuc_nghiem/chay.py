"""Thực nghiệm chương 10, 11, 12, 14. Chạy: python thuc_nghiem/chay.py 10 11 12 14

Mọi thay đổi được thử trên bản sao trong thư mục tạm, mã gốc không đổi.
Cần flutter, dart và git trong PATH.
"""
import json
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

GOC = Path(__file__).resolve().parent
FLUTTER = shutil.which('flutter')
DART = shutil.which('dart')


def chay(lenh, o, dung=True):
    r = subprocess.run([str(x) for x in lenh], cwd=o, capture_output=True, text=True, encoding='utf-8', errors='replace')
    if dung and r.returncode:
        sys.exit(f'{lenh} hỏng:\n{r.stdout[-3000:]}\n{r.stderr[-3000:]}')
    return r


def sao(ten):
    tam = Path(tempfile.mkdtemp(prefix=f'tn{ten}_'))
    bo = shutil.ignore_patterns('.dart_tool', 'build')
    for d in ('mien', 'cua_hang'):
        shutil.copytree(GOC / d, tam / d, ignore=bo)
    return tam


def chuan_bi(o):
    chay([FLUTTER, 'pub', 'get'], o)
    if 'build_runner' in (o / 'pubspec.yaml').read_text(encoding='utf-8'):
        chay([DART, 'run', 'build_runner', 'build'], o)


def kiem_thu(o, *tep):
    """Trả về (đạt, hỏng, giây của các kiểm thử, giây của cả lệnh)."""
    t0 = time.perf_counter()
    r = chay([FLUTTER, 'test', '--no-pub', '--reporter', 'json', *tep], o, dung=False)
    tong = time.perf_counter() - t0
    bat_dau, dat, hong, giay = {}, 0, 0, 0.0
    for dong in r.stdout.splitlines():
        try:
            e = json.loads(dong)
        except ValueError:
            continue
        if not isinstance(e, dict):
            continue
        if e.get('type') == 'testStart':
            bat_dau[e['test']['id']] = e['time']
        elif e.get('type') == 'testDone' and not e['hidden']:
            giay += (e['time'] - bat_dau[e['testID']]) / 1000
            if e['result'] == 'success':
                dat += 1
            else:
                hong += 1
    if dat + hong == 0:
        hong = 1  # không biên dịch được
        print(r.stdout[-1500:], r.stderr[-1500:])
    return dat, hong, giay, tong


def do_lap(ten, ham, lan=5):
    ham()  # lần đầu biên dịch, không tính
    ds = [ham() for _ in range(lan)]
    print(f'KET_QUA {ten}: trung vị {statistics.median(ds):.2f} s, từ {min(ds):.2f} đến {max(ds):.2f} s ({lan} lần)', flush=True)


def ch10():
    o = GOC / 'cua_hang'
    chuan_bi(o)
    for t in ('truoc', 'sau', 'view_model'):
        n = len((o / f'lib/man_hinh/don_hang_{t}.dart').read_text(encoding='utf-8').splitlines())
        print(f'KET_QUA 10 | don_hang_{t}.dart: {n} dòng')
    for t in ('widget_truoc', 'widget_sau', 'view_model'):
        tep = f'test/chuong_10/{t}_test.dart'
        dat, hong, _, _ = kiem_thu(o, tep)
        print(f'KET_QUA 10 | {t}: {dat} đạt, {hong} hỏng')
        kq = []
        do_lap(f'10 | {t}, cả lệnh', lambda: kq.append(kiem_thu(o, tep)) or kq[-1][3])
        print(f'KET_QUA 10 | {t}, riêng thời gian các kiểm thử: trung vị {statistics.median(k[2] for k in kq[1:]):.3f} s')


def ch11():
    mien, app = GOC / 'mien', GOC / 'cua_hang'
    chay([DART, 'pub', 'get'], mien)
    chuan_bi(app)

    def mot():
        t0 = time.perf_counter()
        chay([DART, 'test'], mien)
        return time.perf_counter() - t0

    print('KET_QUA 11 |', chay([DART, 'test'], mien).stdout.strip().splitlines()[-1])
    do_lap('11 | dart test, 10 kiểm thử Domain', mot)
    dat, hong, _, _ = kiem_thu(app, 'test/quy_tac_widget_test.dart')
    print(f'KET_QUA 11 | kiểm thử widget cho cùng quy tắc: {dat} đạt, {hong} hỏng')
    do_lap('11 | flutter test, 10 kiểm thử widget', lambda: kiem_thu(app, 'test/quy_tac_widget_test.dart')[3])
    tam = sao('11')
    f = tam / 'mien/lib/mien.dart'
    f.write_text(f.read_text(encoding='utf-8').replace('library;', "library;\n\nimport 'package:flutter/material.dart';", 1), encoding='utf-8')
    chay([DART, 'pub', 'get'], tam / 'mien')
    for lenh in ('analyze', 'test'):
        r = chay([DART, lenh], tam / 'mien', dung=False)
        dong = [d.strip() for d in (r.stdout + r.stderr).splitlines() if 'package:flutter' in d]
        print(f'KET_QUA 11 | nhập Flutter vào Domain, dart {lenh}: mã thoát {r.returncode} | {dong[0] if dong else ""}')
    shutil.rmtree(tam, ignore_errors=True)


def tang(p):
    for khoa, ten in (('mien/', 'Domain'), ('/du_lieu/', 'Data'), ('/trinh_bay/', 'Presentation'), ('/test/', 'Kiểm thử')):
        if khoa in p:
            return ten
    return 'Khởi tạo và cấu hình'


def thay_doi(tam, ten):
    chay(['git', 'add', '-A'], tam)
    ds = chay(['git', '-c', 'core.quotepath=off', 'diff', '--cached', '--numstat', '--no-renames'], tam).stdout.splitlines()
    dem = {}
    for d in ds:
        them, bot, p = d.split('\t')
        a = dem.setdefault(tang(p), [0, 0, 0])
        a[0] += 1
        a[1] += int(them)
        a[2] += int(bot)
        print(f'  {p}: +{them} -{bot}')
    for t in ('Domain', 'Data', 'Presentation', 'Khởi tạo và cấu hình', 'Kiểm thử'):
        a = dem.get(t, [0, 0, 0])
        print(f'KET_QUA 12 | {ten} | {t}: {a[0]} tệp, +{a[1]} -{a[2]} dòng')
    chay(['git', '-c', 'user.name=tn', '-c', 'user.email=tn@example.com', 'commit', '-qm', ten], tam)


def ch12():
    tam = sao('12')
    app = tam / 'cua_hang'
    (tam / '.gitignore').write_text('.dart_tool/\nbuild/\n*.g.dart\npubspec.lock\n.flutter-plugins*\n', encoding='utf-8')
    chay(['git', 'init', '-q'], tam)
    chay(['git', 'config', 'core.autocrlf', 'false'], tam)
    chay(['git', 'add', '-A'], tam)
    chay(['git', '-c', 'user.name=tn', '-c', 'user.email=tn@example.com', 'commit', '-qm', 'gốc'], tam)
    chuan_bi(app)
    print('KET_QUA 12 | drift: %d đạt, %d hỏng' % kiem_thu(app)[:2], flush=True)
    shutil.copytree(GOC / 'thay_hive', app, dirs_exist_ok=True)
    for t in ('co_so_du_lieu.dart', 'co_so_du_lieu.g.dart'):
        (app / 'lib/du_lieu' / t).unlink()
    thay_doi(tam, 'thay drift bằng hive_ce')
    chuan_bi(app)
    print('KET_QUA 12 | hive_ce: %d đạt, %d hỏng' % kiem_thu(app)[:2], flush=True)
    for t in ('lib/du_lieu/san_pham_model.dart', 'test/ho_tro.dart'):
        f = app / t
        s = f.read_text(encoding='utf-8')
        f.write_text(s.replace('ten_san_pham', 'name').replace('gia_ban', 'price'), encoding='utf-8', newline='\n')
    thay_doi(tam, 'đổi tên hai trường JSON')
    print('KET_QUA 12 | sau khi đổi tên trường: %d đạt, %d hỏng' % kiem_thu(app)[:2])
    shutil.rmtree(tam, ignore_errors=True)


LOI = [
    ('Sai quy tắc phí ở đúng ngưỡng', 'mien/lib/mien.dart', 'tamTinh >= nguongMienPhi', 'tamTinh > nguongMienPhi'),
    ('Quên tải danh sách khi mở màn hình', 'cua_hang/lib/trinh_bay/cubit.dart', '    lamMoi();\n  }\n', '  }\n'),
    ('Sai tên trường JSON', 'cua_hang/lib/du_lieu/san_pham_model.dart', "'gia_ban'", "'giaBan'"),
    ('Nút Đặt hàng không gắn sự kiện', 'cua_hang/lib/trinh_bay/trang.dart', '() => context.read<GioCubit>().dat(_tinh.text)', '() {}'),
    ('Sai địa chỉ điều hướng sau khi đặt', 'cua_hang/lib/trinh_bay/trang.dart', "context.go('/xong/${s.don!.id}')", "context.go('/gio')"),
    ('Tải về nhưng quên ghi vào bộ lưu cục bộ', 'cua_hang/lib/du_lieu/repository.dart', 'await _cucBo.thayTatCa(await _xa.danhSach());', 'await _xa.danhSach();'),
    ('Mất mạng bị báo thành lỗi máy chủ', 'cua_hang/lib/du_lieu/repository.dart', '        const MatKetNoi(),', '        const LoiMayChu(),'),
    ('Đặt xong không xóa giỏ', 'cua_hang/lib/trinh_bay/cubit.dart', 'GioState(don: don)', 'GioState(gio: gio, don: don)'),
    ('Không khóa nút khi đang gửi', 'cua_hang/lib/trinh_bay/trang.dart', 's.dangGui\n                  ? null\n                  : () =>', '() =>'),
    ('Sai đường dẫn API đặt hàng', 'cua_hang/lib/du_lieu/repository.dart', "'/don-hang'", "'/donhang'"),
]
MUC = [('đơn vị', 'test/don_vi_test.dart'), ('widget', 'test/widget_test.dart'), ('tích hợp', 'test/tich_hop_test.dart')]


def ch14():
    tam = sao('14')
    app = tam / 'cua_hang'
    chuan_bi(app)
    for ten, tep in MUC:
        dat, hong, _, _ = kiem_thu(app, tep)
        print(f'KET_QUA 14 | chưa gieo lỗi, mức {ten}: {dat} đạt, {hong} hỏng')
        do_lap(f'14 | mức {ten}, cả lệnh', lambda: kiem_thu(app, tep)[3])
    dem = dict.fromkeys([m[0] for m in MUC], 0)
    for ten, tep, cu, moi in LOI:
        f = tam / tep
        goc = f.read_text(encoding='utf-8')
        assert goc.count(cu) == 1, (ten, goc.count(cu))
        f.write_text(goc.replace(cu, moi), encoding='utf-8', newline='\n')
        kq = []
        for m, t in MUC:
            hong = kiem_thu(app, t)[1]
            dem[m] += hong > 0
            kq.append(f'{m}: {"phát hiện" if hong else "không"}')
        print(f'KET_QUA 14 | {ten} | ' + ', '.join(kq), flush=True)
        f.write_text(goc, encoding='utf-8', newline='\n')
    print('KET_QUA 14 | số lỗi phát hiện trên 10:', dem)
    shutil.rmtree(tam, ignore_errors=True)


if __name__ == '__main__':
    print(chay([FLUTTER, '--version'], GOC).stdout.strip())
    for c in sys.argv[1:] or ['10', '11', '12', '14']:
        globals()[f'ch{c}']()
