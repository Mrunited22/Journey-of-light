# Kontrak JSON — Level & Dialog (v1)

Dikunci koordinator untuk vertical slice Mission 1 pada 2026-12-19 WITA.
Agen 2 menulis data level, Agen 1 menulis dialog, Agen 3 menulis
pembacanya di GDScript. Perubahan kontrak hanya lewat koordinator.

Semua koordinat dalam piksel dunia, titik asal kiri-atas, y membesar ke
bawah. Satuan acuan: tile 32 piksel. Viewport dasar 640×360.

## Level: `game/data/levels/mission_1_layout.json`

```json
{
  "version": 1,
  "mission_id": "mission_1",
  "title": "Oasis Journey",
  "width_px": 3200,
  "spawn": { "x": 64, "y": 288 },
  "camel_spawn": { "x": 128, "y": 288 },
  "platforms": [
    { "x": 0, "y": 320, "w": 640, "h": 40, "kind": "ground" }
  ],
  "climbables": [
    { "x": 700, "y": 224, "w": 32, "h": 96, "kind": "ladder" }
  ],
  "entities": [
    { "id": "tetua_aka", "kind": "npc", "role": "tetua_aka", "x": 220, "y": 288 },
    { "id": "anak_kecil", "kind": "npc", "role": "thirsty_child", "x": 760, "y": 288 },
    { "id": "water_1", "kind": "water_source", "x": 640, "y": 288, "amount": 1 },
    { "id": "guard_1", "kind": "guard", "x": 1500, "y": 288,
      "patrol": { "x_min": 1400, "x_max": 1650 }, "facing": -1 },
    { "id": "captive_1", "kind": "captive", "x": 1900, "y": 288 },
    { "id": "well_gate", "kind": "gate", "x": 2200, "y": 256, "locked": true },
    { "id": "checkpoint_1", "kind": "checkpoint", "x": 1200, "y": 288 },
    { "id": "camel_wait", "kind": "camel_rest", "x": 1100, "y": 288 }
  ],
  "triggers": [
    { "id": "intro_oasis", "x": 180, "w": 96, "dialog_id": "m1_intro", "once": true }
  ],
  "goal": { "x": 3100, "kind": "exit", "requires": ["captive_freed", "well_open"] }
}
```

`kind` platform: `ground`, `roof`, `bridge`, `broken_bridge`, `aqueduct`.
`kind` entitas: `npc`, `captive`, `guard`, `water_source`, `supplies`,
`gate`, `checkpoint`, `camel_rest`. Jenis baru ditambahkan koordinator
ke daftar ini dulu.

Keadaan cerita minimum yang harus dikenali gameplay:
`amanah_received`, `child_helped`, `captive_freed`, `well_open`.

## Dialog: `game/data/dialog/mission_1_dialog.json`

```json
{
  "version": 1,
  "dialogs": {
    "m1_intro": {
      "source_tag": "fiksi",
      "lines": [
        { "speaker": "Tetua Aka", "text": "..." },
        { "speaker": "Hamza", "text": "..." }
      ]
    }
  }
}
```

`source_tag` wajib salah satu: `fakta`, `inspirasi`, `fiksi`.
Pembicara tidak boleh Nabi; dialog tidak mengatasnamakan Nabi.
