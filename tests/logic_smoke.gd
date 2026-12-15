extends SceneTree
## Smoke test logic murni integrasi smartphone (BELUM PERNAH DIJALANKAN saat dibuat; jalankan sendiri):
##   godot --headless --path . -s tests/logic_smoke.gd
## Menguji ChatRescue (Level 2), DocsWorkspace (Level 5), dan aturan TextCheck Level 4. Keluar dengan kode 1 jika ada yang gagal.

var _fail: int = 0


func _check(cond: bool, label: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + label)
	if not cond:
		_fail += 1


func _initialize() -> void:
	_test_rescue()
	_test_workspace()
	_test_rewrite_rule()
	print("Selesai: %d gagal" % _fail)
	quit(1 if _fail > 0 else 0)


func _test_rescue() -> void:
	var cfg: Dictionary = UIKit.read_json("res://data/minigames/group_rescue.json")
	var st: Dictionary = ChatRescue.make_state()
	var m := func(who: String, text: String) -> Dictionary: return {"from": who, "text": text}
	ChatRescue.save_evidence(cfg, st, "m1", m.call("naya", "Selamat siang semuanya!"))
	_check(int(st["mistakes"]) == 1, "menyimpan pesan biasa dihitung salah")
	ChatRescue.report_message(cfg, st, "m5", m.call("naya", "Eh, itu agak keterlaluan"))
	_check(int(st["mistakes"]) == 2, "melaporkan pesan pembela dihitung salah")
	ChatRescue.save_evidence(cfg, st, "m2", m.call("dito", "Bima kayak siput"))
	ChatRescue.save_evidence(cfg, st, "m2", m.call("dito", "Bima kayak siput"))
	_check(st["saved"].size() == 1, "bukti yang sama tidak dihitung dua kali")
	ChatRescue.save_evidence(cfg, st, "m3", m.call("caca", "wkwkwk"))
	_check(not bool(st["done"]), "belum selesai sebelum laporan cukup")
	ChatRescue.report_message(cfg, st, "m2", m.call("dito", "x"))
	ChatRescue.report_message(cfg, st, "m3", m.call("caca", "x"))
	_check(bool(st["done"]), "selesai setelah 2 bukti + 2 laporan")
	var r: Dictionary = ChatRescue.result(st)
	_check(int(r["score"]) == 80 and int(r["mistakes"]) == 2, "skor = 100 - 10 x kesalahan")


func _test_workspace() -> void:
	var cfg: Dictionary = UIKit.read_json("res://data/minigames/workspace.json")
	var st: Dictionary = DocsWorkspace.make_state(cfg)
	_check(not DocsWorkspace.send_info(st, cfg), "kirim ditolak sebelum Bima diundang")
	DocsWorkspace.invite(st, cfg, "asing")
	_check(not st["members"].has("asing"), "akun asing tidak bisa diundang")
	DocsWorkspace.invite(st, cfg, "bima")
	_check(st["members"].has("bima") and int(st["access"]["bima"]) == 1, "Bima diundang dengan akses Hanya lihat")
	_check(not DocsWorkspace.send_info(st, cfg), "kirim ditolak jika akses Bima belum Bisa edit")
	DocsWorkspace.set_access(st, "bima", 2)
	_check(int(st["access"]["bima"]) == 2, "akses Bima menjadi Bisa edit")
	var plan := {"t1": "caca", "t2": "naya", "t3": "dito", "t4": "raka", "t5": "bima", "t6": "bima"}
	for tid in plan:
		st["assign"][tid] = plan[tid]
	_check(DocsWorkspace.send_info(st, cfg), "pembagian adil diterima")
	_check(GameManager.doc_state.has("assign") and GameManager.doc_state["assign"].size() == 6, "doc_state tertulis (format lama)")
	var r: Dictionary = DocsWorkspace.result(st)
	_check(bool(r["bima_included"]) and int(r["score"]) >= 60, "hasil Level 5 valid")
	GameManager.doc_state = {}


func _test_rewrite_rule() -> void:
	var cfg: Dictionary = UIKit.read_json("res://data/minigames/rewrite_l4.json")
	var rule: Dictionary = cfg["rule"]
	_check(not bool(TextCheck.evaluate(String(cfg["original"]), rule)["ok"]), "draf emosional ditolak")
	_check(bool(TextCheck.evaluate("Maaf ya Dito, kita sepertinya salah paham. Maksudku tadi bercanda, bukan menyindir. Yuk kita bicarakan baik-baik.", rule)["ok"]), "contoh jawaban diterima")
	_check(bool(TextCheck.evaluate("Dito, maaf ya tadi aku cuma bercanda. Ayo kita kerjakan bareng.", rule)["ok"]), "susunan kata berbeda tetap diterima")
	_check(not bool(TextCheck.evaluate("Terserah kamu deh, aku tidak peduli.", rule)["ok"]), "balasan acuh ditolak")
