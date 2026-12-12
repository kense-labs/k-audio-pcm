import std;
import audio_pcm from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let bytes = "\0\x80\0\x40\0\0\0\xc0"; let samples = [-1.0, 0.5, 0.0, -0.5];
    var k = 0;
    for n in 9 { for channels in 4 { for cap in 5 { for mode in 2 {
        let rate = if mode == 0 { 7999 } else { 8000 };
        var meta = audio_pcm::Stream { frames: 99, .. }; var dst: f64[4] = [2.0; 4];
        let rc = audio_pcm::read_frames(bytes[0..n], rate, channels, channels, dst[0..cap], meta);
        let want = mode == 1 && ((channels == 1 && n % 2 == 0) || (channels == 2 && n % 4 == 0)) && cap * 2 >= n;
        var ok = meta.frames == (if want { if channels == 1 { n / 2 } else { n / 4 } } else { 99 });
        for i in 4 { ok = ok && dst[i] == (if want && i * 2 < n { samples[i] } else { 2.0 }); }
        law(k, want, rc == 0, ok); k += 1;
    } } } }
}
