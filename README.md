# tigr_flv

FLV mux/demux, AVC and AAC sequence headers for FLV/RTMP, and AMF0. Sans-IO, pure Tigr, no dependencies.

Use it from a checkout with `daomai build app.tg --path <this repo>` (not released yet).

```python
from tigr_flv import flv_header, flv_tag, aac_sequence_header, AacConfig
cfg: AacConfig = AacConfig()
cfg.sample_rate = 48000
out: list[u8] = flv_header(True, False)
out.extend(flv_tag(8, 0, aac_sequence_header(cfg.encode())))
print(len(out))
```

API and examples: [tigr_flv/docs](tigr_flv/docs/README.md).

## Tests

    daomai build tests\test_flv.tg --path . -o work\t.exe; work\t.exe
    powershell -File tests\interop.ps1 -Ffmpeg <ffmpeg.exe>     # needs ..\tigr_fs and ..\tigr_win32
