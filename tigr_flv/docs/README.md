# tigr_flv

- [Demux](#demux) - [Mux](#mux) - [AMF0](#amf0) - [Limits](#limits)

All of it is sans-IO: bytes in (`list[u8]`), values out. Run `docs` snippets with `daomai build x.tg --path <repo>`.

## Demux

```python
from tigr_flv import FlvDemuxer, FlvTag, flv_header, flv_tag, avc_frame, parse_video

data: list[u8] = flv_header(False, True)
nal: list[u8] = [u8(0), u8(0), u8(0), u8(1), u8(101)]
data.extend(flv_tag(9, 0, avc_frame(True, 0, nal)))

d: FlvDemuxer = FlvDemuxer()
d.feed(data)                 # any fragment sizes
while d.ready():
    t: FlvTag = d.next()
    v = parse_video(t.data)
    print(t.kind, t.timestamp, v.is_key(), len(v.data))   # 9 0 True 5
print(d.err == "")
```

## Mux

`flv_header`, then `flv_tag(kind, timestamp_ms, body)` per message. Bodies come from
`avc_sequence_header(avcC)`, `avc_frame(key, pts_minus_dts_ms, avcc)`, `aac_sequence_header(asc)`,
`aac_frame(raw)` and `on_metadata(object)`. The same bodies are RTMP audio/video messages.
Encoders that emit Annex B: `avc_config_from_annexb(extradata).encode()` and `annexb_to_avcc(packet)`.

## AMF0

`amf_encode(out, value)` and `AmfReader(data, start)` with `more()` / `read()`; check `err`.

## Limits

AMF0 depth 16 and 4096 values; no references, typed objects or AMF3. Enhanced RTMP (FourCC)
video is detected (`VideoData.enhanced`), not parsed. No seeking or keyframe index.
