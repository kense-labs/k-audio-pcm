import std;
import audio_pcm from "..";
import math;
fn main() {
    var stereo: f64[960] = [0.0; 960];
    for i in 480 { let t = 6.283185307179586 * i / 48000.0; stereo[2 * i] = sin(440.0 * t); stereo[2 * i + 1] = 0.5 * sin(880.0 * t); }
    var data = str(""); assert(audio_pcm::write_frames(stereo[..], 48000, 2, data) == 0 && data.len == 1920);
    var meta = audio_pcm::Stream { .. }; var result: f64[960] = [0.0; 960];
    assert(audio_pcm::read_frames(data, 48000, 2, 2, result[..], meta) == 0 && meta.frames == 480 && meta.rate == 48000 && meta.channels == 2);
    for i in 960 { assert(abs(stereo[i] - result[i]) <= 1.0 / 32768.0); }
    var mono: f64[480] = [0.0; 480]; var other = audio_pcm::Stream { .. };
    assert(audio_pcm::read_frames(data, 48000, 2, 1, mono[..], other) == 0 && other.channels == 1);
    for j in 480 { assert(mono[j] == (result[2 * j] + result[2 * j + 1]) / 2.0); }
    var single = str(""); assert(audio_pcm::write_frames(mono[..], 48000, 1, single) == 0);
    assert(audio_pcm::read_frames(single, 48000, 1, 2, result[..], other) == 0);
    for j in 480 { assert(result[2 * j] == result[2 * j + 1] && abs(mono[j] - result[2 * j]) <= 1.0 / 32768.0); }
    assert(audio_pcm::pcm_diagnostic(audio_pcm::read_frames(data[0..1919], 48000, 2, 2, result[..], meta)) == "incomplete frame" && meta.frames == 480);
    assert(audio_pcm::read_frames("\0\0\0\0", 8000, 1, 1, mono[..], other) == 0 && mono[0] == 0.0 && mono[1] == 0.0);
    assert(audio_pcm::read_frames("\0\0\0\0", 8000, 2, 2, result[..], other) == 0 && audio_pcm::read_frames("\0\0\0\0", 8000, 2, 1, mono[..], other) == 0);
    print("E2E OK");
}
