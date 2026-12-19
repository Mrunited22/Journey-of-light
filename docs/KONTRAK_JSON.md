# Kontrak JSON — Level & Dialog (DRAF v0)

Kontrak antar-agen: Agen 2 menulis data level, Agen 1 menulis dialog,
Agen 3 menulis pembacanya di GDScript. Perubahan kontrak hanya lewat
koordinator, dan versi naik setiap ada perubahan yang mematahkan pembaca.

Semua koordinat dalam piksel dunia, titik asal kiri-atas, y membesar ke
bawah. Satuan acuan: tile 32 piksel (lihat `SPESIFIKASI_VISUAL.md`).

## Level: `game/data/levels/mission_X_layout.json`

```json
{
  "version": 0,
  "mission_id": "mission_1",
  "title": "Oasis Journey",
  "width_px": 3200,
  "spawn": { "x": 64, "y": 288 },
  "platforms": [
    { "x": 0, "y": 320, "w": 640, "h": 32, "kind": "ground" }
  ],
  "climbables": [
    { "x": 700, "y": 224, "w": 32, "h": 96, "kind": "ladder" }
  ],
  "entities": [
    { "id": "captive_1", "kind": "captive", "x": 1200, "y": 288 },
    { "id": "guard_1", "kind": "guard", "x": 1500, "y": 288,
      "patrol": { "x_min": 1400, "x_max": 1650 } },
    { "id": "water_1", "kind": "water", "x": 900, "y": 288, "amount": 1 }
  ],
  "triggers": [
    { "id": "intro_oasis", "x": 320, "dialog_id": "m1_intro", "once": true }
  ],
  "goal": { "x": 3100, "kind": "exit" }
}
```

`kind` platform: `ground`, `bridge`, `broken_bridge`, `aqueduct`.
`kind` entitas: `captive`, `guard`, `water`, `supplies`, `checkpoint`,
`camel_rest`. Jenis baru ditambahkan koordinator ke daftar ini dulu.

## Dialog: `game/data/dialog/mission_X_dialog.json`

```json
{
  "version": 0,
  "dialogs": {
    "m1_intro": {
      "source_tag": "fiksi",
      "lines": [
        { "speaker": "warga", "text": "..." },
        { "speaker": "pengembara", "text": "..." }
      ]
    }
  }
}
```

`source_tag` wajib salah satu: `fakta`, `inspirasi`, `fiksi`.
Pembicara tidak boleh Nabi; dialog tidak mengatasnamakan Nabi.
