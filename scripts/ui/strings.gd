extends RefCounted

const COPY := {
	"play": ["Oyna", "Play"],
	"levels": ["Bölüm seç", "Select level"],
	"settings": ["Ayarlar", "Settings"],
	"progress": ["%d / 16 teslimat", "%d / 16 delivered"],
	"language": ["Dil", "Language"],
	"sound": ["Ses efektleri", "Sound effects"],
	"animations": ["Animasyonlar", "Animations"],
	"on": ["Açık", "On"],
	"off": ["Kapalı", "Off"],
	"help": ["Nasıl oynanır?", "How to play"],
	"level": ["BÖLÜM %02d", "LEVEL %02d"],
	"moves": ["Hamle", "Moves"],
	"inside": ["Hedefte", "Inside"],
	"best": ["En iyi", "Best"],
	"record": ["En iyi hamle sayın kutuların altında.", "Your best move count is below each number."],
	"locked": ["Yeni bölüm için önceki teslimatı tamamla.", "Finish the previous delivery to unlock the next."],
	"choose": ["Sarı bir ekleme dokun", "Tap a yellow joint"],
	"selected": ["%d. eklem   /   %d paket döner", "Joint %d   /   %d to turn"],
	"only_left": ["Bu eklem yalnızca sola döner", "This joint only turns left"],
	"only_right": ["Bu eklem yalnızca sağa döner", "This joint only turns right"],
	"left": ["Sola 90°", "Left 90°"],
	"right": ["Sağa 90°", "Right 90°"],
	"undo": ["Geri al", "Undo"],
	"restart": ["Baştan", "Restart"],
	"direction": ["Bu eklem o yönde dönemez. Üzerindeki oku izle.", "This joint only turns the way its arrow points."],
	"bounds": ["İşaretli paket alanın dışına çıkıyor.", "The marked parcel would land outside the board."],
	"blocked": ["Çarpı işaretli hücreye paket bırakamazsın.", "A parcel cannot land on a crossed-out tile."],
	"overlap": ["İki paket aynı yere iniyor. Başka bir eklem dene.", "Two parcels would land together. Try another joint."],
	"save_error": ["İlerleme cihaza kaydedilemedi.", "Could not save on this device."],
	"done": ["Teslim edildi!", "Delivered!"],
	"all_done": ["16 teslimat tamam!", "All 16 delivered!"],
	"next": ["Sonraki bölüm", "Next level"],
	"replay": ["Tekrar oyna", "Play again"],
	"home": ["Ana menü", "Main menu"],
	"goal": [
		"Tüm paketleri yeşil çerçeveye sığdır. Boş yer kalabilir. Kilitli ilk paket sabittir.",
		"Fit every parcel in the green frame. Gaps are fine. The first parcel is fixed."
	],
	"joint_rule": [
		"Sarı bir eklem seç. Sonraki paketlerin tümü, önceki paketin çevresinde 90° döner.",
		"Pick a yellow joint. All parcels after it turn 90° around the parcel just before it."
	],
	"lift": [
		"Dönerken paketler havaya kalkar. Engellerin üzerinden geçebilirler. Yalnızca iniş yerleri sayılır.",
		"Parcels lift up as they turn. They can pass over obstacles. Only the landing cells count."
	],
	"collision": [
		"Paketler üst üste, çarpıların üstüne veya alanın dışına inemez. Kırmızı çarpılar hatayı gösterir.",
		"Parcels cannot land on each other, on crosses or off the board. Red crosses mark conflicts."
	],
	"arrow": [
		"Eklemde ok varsa yalnızca o yönde döner. Mavi oklar solu, mercan rengi oklar sağı gösterir.",
		"An arrow on a joint allows only that turn. Blue shows the left preview, coral the right."
	],
	"socket": [
		"Yıldız varsa yıldızlı son paketi o yuvaya getir. İstediğin kadar geri alabilirsin.",
		"If there is a star, place the last parcel on it. Undo as many times as you like."
	],
	"ok": ["Anladım", "Got it"],
	"credits": ["Lisanslar", "Licenses"],
	"page": ["Sayfa %d / %d", "Page %d / %d"],
}

var language := "tr"


func t(key: String) -> String:
	return COPY[key][0 if language == "tr" else 1]
