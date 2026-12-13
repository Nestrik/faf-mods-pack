"""Collect a unit brief and run the selected Blender builder."""

import argparse
import importlib.util
import json
from pathlib import Path
import sys


HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
COMMON = {
    "profile": "Как собирать модель? tracked_gatling, tripod_walker или assembly",
    "name": "Как назвать юнит?",
    "faction": "Какая фракция и её визуальный стиль?",
    "tier": "Какой уровень юнита? T1, T2, T3 или Experimental",
    "role": "Какова роль юнита и какие признаки должны читаться с игровой камеры?",
}
FIELDS = {
    "tracked_gatling": {
        "track": "Задай параметры гусениц и число траков на сторону (JSON-объект)",
        "gun": "Задай число стволов и точки наведения (JSON-объект)",
        "animation": "Задай длительность, движение и моменты вспышек (JSON-объект)",
        "budget": "Сколько треугольников отвести каждому узлу (JSON-объект)?",
    },
    "tripod_walker": {
        "appearance.palette": "Какие основные цвета корпуса и акценты (JSON-массив: корпус, акцент)?",
        "body.width": "Какова ширина центрального корпуса в единицах модели (число)?",
        "body.length": "Какова длина центрального корпуса в единицах модели (число)?",
        "body.hip_height": "На какой высоте находятся тазовые шарниры (число)?",
        "walk.legs": "Сколько ног и какая схема опоры? Для этого профиля укажи 6",
        "walk.stride": "Какое расстояние проходит корпус за один полный цикл (число)?",
        "walk.lift": "На какую высоту поднимается стопа (число)?",
        "walk.cycles": "Сколько циклов походки показать (целое число)?",
        "walk.start": "На каком кадре начинается ходьба (целое число)?",
        "walk.stop": "На каком кадре робот останавливается (целое число)?",
        "weapons.launchers": "Сколько поворотных ракетных установок? (число)",
        "weapons.missiles_per_launcher": "Сколько ракет в залпе каждой установки? (число)",
        "weapons.launch_pitch_deg": "Как высоко подняты установки в момент залпа (градусы, число)?",
        "weapons.launch_frames": "На каких кадрах установки делают залпы (JSON-массив)?",
        "weapons.laser": "Нужно центральное лазерное орудие? true или false",
        "animation.fps": "Сколько кадров в секунду у анимации (целое число)?",
        "animation.end": "На каком кадре заканчивается анимация (целое число)?",
        "budget": "Сколько треугольников отвести корпусу, ногам, установкам и лазеру (JSON-объект)?",
    },
    "assembly": {
        "model.bones": "Какие кости, родители и точки крепления нужны (JSON-массив)?",
        "model.parts": "Из каких деталей состоит модель и к каким костям они привязаны (JSON-массив)?",
        "model.actions": "Какие движения и ключевые кадры добавить? Для статичной модели укажи []",
        "budget": "Как распределить треугольники по узлам (JSON-объект)?",
    },
}
PROFILES = {
    "tracked_gatling": ROOT / "t3-gatling-tank" / "build_tank.py",
    "tripod_walker": ROOT / "cybran-hexarch" / "build_hexarch.py",
    "assembly": HERE / "build_assembly.py",
}
TYPED = {"track", "gun", "animation", "budget", "appearance.palette", "weapons.laser",
         "model.bones", "model.parts", "model.actions"}


def at_path(data, path):
    value = data
    for key in path.split("."):
        if not isinstance(value, dict):
            return None
        value = value.get(key)
    return value


def set_path(data, path, value):
    *parents, key = path.split(".")
    for parent in parents:
        if not isinstance(data.get(parent), dict):
            data[parent] = {}
        data = data[parent]
    data[key] = value


def open_questions(data):
    profile = data.get("profile")
    fields = COMMON | FIELDS.get(profile, {})
    if profile == "tripod_walker" and at_path(data, "weapons.laser") is True:
        fields["weapons.laser_frames"] = "Когда начинается и заканчивается луч (JSON-массив из двух кадров)?"
    return {key: prompt for key, prompt in fields.items()
            if at_path(data, key) is None or at_path(data, key) == ""}


def collect(data):
    while missing := open_questions(data):
        field, prompt = next(iter(missing.items()))
        try:
            answer = input(f"{prompt}\n{field}> ").strip()
        except EOFError:
            return
        if not answer:
            continue
        try:
            value = json.loads(answer) if field in TYPED or "." in field else answer
        except json.JSONDecodeError:
            print("Нужен корректный JSON.", file=sys.stderr)
            continue
        if field == "profile" and value not in PROFILES:
            print("Выбери один из указанных профилей.", file=sys.stderr)
            continue
        set_path(data, field, value)


def load_builder(profile):
    if profile not in PROFILES:
        raise SystemExit(f"Неизвестный профиль {profile!r}. Доступны: {', '.join(PROFILES)}.")
    spec = importlib.util.spec_from_file_location(f"faf_{profile}", PROFILES[profile])
    module = importlib.util.module_from_spec(spec)
    sys.path.insert(0, str(HERE))
    sys.modules[spec.name] = module
    spec.loader.exec_module(module)
    return module


def main(argv=None):
    for stream in (sys.stdout, sys.stderr):
        if hasattr(stream, "reconfigure"):
            stream.reconfigure(encoding="utf-8")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--spec", type=Path, required=True)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--turret-glb", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--ask", action="store_true", help="Read missing answers from stdin")
    mode.add_argument("--non-interactive", action="store_true", help="Report missing fields without prompting")
    parser.add_argument("--questions", action="store_true", help="Print missing fields without loading Blender")
    parser.add_argument("--resolved", type=Path, help="Save the completed brief here")
    args = parser.parse_args(argv)
    data = json.loads(args.spec.read_text(encoding="utf-8-sig"))
    if not isinstance(data, dict):
        raise SystemExit("Техническое задание должно быть JSON-объектом.")
    if args.questions:
        print(json.dumps(open_questions(data), ensure_ascii=False, indent=2))
        return
    if open_questions(data) and (args.ask or (not args.non_interactive and sys.stdin and sys.stdin.isatty())):
        collect(data)
    if missing := open_questions(data):
        fields = "\n".join(f"  {key} — {question}" for key, question in missing.items())
        raise SystemExit(f"Для сборки нужны ответы:\n{fields}")
    if args.resolved:
        args.resolved.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    if not args.output:
        if args.resolved:
            return
        parser.error("use --output to build the .blend")
    if args.output.suffix.lower() != ".blend":
        parser.error("--output must be a .blend file")
    profile = data["profile"]
    builder = load_builder(profile)
    if profile == "tracked_gatling":
        builder.validate_spec(data)
        builder.build(data, args.output.resolve(), args.turret_glb.resolve() if args.turret_glb else None)
    else:
        if args.turret_glb:
            parser.error("--turret-glb applies to tracked_gatling")
        if profile == "assembly":
            builder.build(data, args.output.resolve(), args.spec.resolve().parent)
        else:
            builder.build(data, args.output.resolve())


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else None)
