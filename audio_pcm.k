namespace audio_pcm;
import std;
import math;
struct Stream { rate: i64 = 0, channels: i64 = 0, frames: i64 = 0, }
inline fn pcm_diagnostic(rc: i64) -> const u8[:] {
    let names = ["ok", "invalid configuration", "incomplete frame", "insufficient output", "invalid sample"];
    if rc < 0 || rc >= names.len { return "unknown"; } return names[rc];
}
inline fn valid(rate: i64, channels: i64) -> bool { return rate >= 8000 && rate <= 384000 && (channels == 1 || channels == 2); }
inline fn s16_norm(lo: u8, hi: u8) -> f64 {
    let raw = (((hi as! u16) << 8) | (lo as! u16)) as! i16;
    return (raw as f64) * 0.000030517578125;
}
inline fn read_frames(src: const u8[:], rate: i64, channels: i64, dest_channels: i64, dst: f64[:], info: Stream&) -> i64 {
    if !valid(rate, channels) || !valid(rate, dest_channels) { return 1; }
    let stride = channels << 1;
    if (src.len & (stride - 1)) != 0 { return 2; }
    let count = src.len >> channels; if count > dst.len / dest_channels { return 3; }
    if channels == 2 && dest_channels == 2 {
        let sb = src[0..count * 4]; let db = dst[0..count * 2];
        var i = 0;
        while i + 4 <= count {
            let b = i << 2; let o = i << 1;
            let f0 = s16_norm(sb[b], sb[b + 1]); let f1 = s16_norm(sb[b + 2], sb[b + 3]);
            let f2 = s16_norm(sb[b + 4], sb[b + 5]); let f3 = s16_norm(sb[b + 6], sb[b + 7]);
            let f4 = s16_norm(sb[b + 8], sb[b + 9]); let f5 = s16_norm(sb[b + 10], sb[b + 11]);
            let f6 = s16_norm(sb[b + 12], sb[b + 13]); let f7 = s16_norm(sb[b + 14], sb[b + 15]);
            db[o] = f0; db[o + 1] = f1; db[o + 2] = f2; db[o + 3] = f3;
            db[o + 4] = f4; db[o + 5] = f5; db[o + 6] = f6; db[o + 7] = f7;
            i += 4;
        }
        while i < count {
            let b = i << 2; let o = i << 1;
            let f0 = s16_norm(sb[b], sb[b + 1]); let f1 = s16_norm(sb[b + 2], sb[b + 3]);
            db[o] = f0; db[o + 1] = f1;
            i += 1;
        }
    } else if channels == 2 {
        let sb = src[0..count * 4]; let db = dst[0..count];
        var i = 0;
        while i + 4 <= count {
            let b = i << 2;
            let m0 = (s16_norm(sb[b], sb[b + 1]) + s16_norm(sb[b + 2], sb[b + 3])) * 0.5;
            let m1 = (s16_norm(sb[b + 4], sb[b + 5]) + s16_norm(sb[b + 6], sb[b + 7])) * 0.5;
            let m2 = (s16_norm(sb[b + 8], sb[b + 9]) + s16_norm(sb[b + 10], sb[b + 11])) * 0.5;
            let m3 = (s16_norm(sb[b + 12], sb[b + 13]) + s16_norm(sb[b + 14], sb[b + 15])) * 0.5;
            db[i] = m0; db[i + 1] = m1; db[i + 2] = m2; db[i + 3] = m3;
            i += 4;
        }
        while i < count {
            let b = i << 2;
            db[i] = (s16_norm(sb[b], sb[b + 1]) + s16_norm(sb[b + 2], sb[b + 3])) * 0.5;
            i += 1;
        }
    } else if dest_channels == 2 {
        let sb = src[0..count * 2]; let db = dst[0..count * 2];
        for i in count {
            let b = i << 1; let s0 = s16_norm(sb[b], sb[b + 1]);
            db[b] = s0; db[b + 1] = s0;
        }
    } else {
        let sb = src[0..count * 2]; let db = dst[0..count];
        for i in count { let b = i << 1; db[i] = s16_norm(sb[b], sb[b + 1]); }
    }
    info = Stream { rate: rate, channels: dest_channels, frames: count }; return 0;
}
inline fn write_frames(src: const f64[:], rate: i64, channels: i64, out: u8[>..]&) -> i64 {
    if !valid(rate, channels) { return 1; } if (src.len & (channels - 1)) != 0 { return 2; }
    for v in src { if !is_finite(v) || v < -1.0 || v > 1.0 { return 4; } }
    for v in src {
        var n = round(v * 32768.0) as i64; if n > 32767 { n = 32767; } if n < 0 { n += 65536; }
        out.push((n & 255) as u8); out.push(((n >> 8) & 255) as u8);
    }
    return 0;
}
