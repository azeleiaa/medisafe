// Live view untuk Windows: screenshot emulator Android tiap 3 detik via adb.
import { execFile } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
const outDir = path.resolve('.builder/artifacts/live');
fs.mkdirSync(outDir, { recursive: true });
function snap() {
  const tmp = path.join(outDir, 'android.tmp.png');
  const dst = path.join(outDir, 'android.png');
  const proc = execFile('adb', ['exec-out', 'screencap', '-p'], { encoding: 'buffer', maxBuffer: 32 * 1024 * 1024 });
  const chunks = [];
  proc.stdout.on('data', (d) => chunks.push(d));
  proc.on('close', (code) => {
    if (code === 0 && chunks.length) {
      let buf = Buffer.concat(chunks);
      // adb exec-out di Windows sering menyisipkan \r; bersihkan LF ganda
      // PNG diawali 89 50 4E 47 - cari header pertama
      const pngMagic = Buffer.from([0x89, 0x50, 0x4e, 0x47]);
      const idx = buf.indexOf(pngMagic);
      if (idx > 0) buf = buf.subarray(idx);
      buf = Buffer.from(buf.toString('binary').replace(/\r\n/g, '\n'), 'binary');
      if (buf.length > 1000) { fs.writeFileSync(tmp, buf); fs.renameSync(tmp, dst); }
    }
    setTimeout(snap, 3000);
  });
  proc.on('error', () => setTimeout(snap, 3000));
}
snap();
console.log('liveview-android berjalan, output .builder/artifacts/live/android.png');
