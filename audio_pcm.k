namespace audio_pcm;
import std;
import math;
struct Stream { rate: i64 = 0, channels: i64 = 0, frames: i64 = 0, }
fn pcm_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid configuration", "incomplete frame", "insufficient output", "invalid sample"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
fn valid(rate: i64, channels: i64) -> bool { return rate >= 8000 && rate <= 384000 && (channels == 1 || channels == 2); }
fn read_frames(src: const u8[:], rate: i64, channels: i64, dest_channels: i64, dst: f64[:], info: Stream&) -> i64 {
    if !valid(rate, channels) || !valid(rate, dest_channels) { return 1; }
    let stride = channels * 2;
    if src.len % stride != 0 { return 2; }
    let count = src.len / stride; if count > dst.len / dest_channels { return 3; }
    for i in count {
        var samples: f64[2] = [0.0; 2];
        for c in channels {
            let at = i * stride + 2 * c; var n = (src[at + 1] as i64) * 256 + src[at]; if n >= 32768 { n -= 65536; }
            samples[c] = n / 32768.0;
        }
        if dest_channels == 1 { dst[i] = if channels == 1 { samples[0] } else { (samples[0] + samples[1]) / 2.0 }; }
        else { dst[2 * i] = samples[0]; dst[2 * i + 1] = samples[channels - 1]; }
    }
    info = Stream { rate: rate, channels: dest_channels, frames: count }; return 0;
}
fn write_frames(src: const f64[:], rate: i64, channels: i64, out: u8[>..]&) -> i64 {
    if !valid(rate, channels) { return 1; } if src.len % channels != 0 { return 2; }
    for v in src { if !is_finite(v) || v < -1.0 || v > 1.0 { return 4; } }
    for v in src {
        var n = round(v * 32768.0) as i64; if n > 32767 { n = 32767; } if n < 0 { n += 65536; }
        out.push((n % 256) as u8); out.push((n / 256) as u8);
    }
    return 0;
}
