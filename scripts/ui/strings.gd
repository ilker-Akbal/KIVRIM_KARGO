extends RefCounted

const COPY := {
	"play": ["Oyna", "Play"],
	"levels": ["Bölüm seç", "Select level"],
	"settings": ["Ayarlar", "Settings"],
	"progress": ["%d / %d teslimat", "%d / %d delivered"],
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
	"hint": ["İpucu", "Hint"],
	"hint_left": ["%d. eklemi 90° sola döndür.", "Turn joint %d left by 90°."],
	"hint_right": ["%d. eklemi 90° sağa döndür.", "Turn joint %d right by 90°."],
	"no_hint": ["Bu konum için ipucu bulunamadı. Bir hamleyi geri alabilirsin.", "No hint found here. You can undo a move."],
	"joints": ["Eklem", "Joint"],
	"lift_path": [
		"Paketler noktalı yay boyunca engelin üstünden geçebilir. Yalnızca iniş yeri önemli.",
		"Parcels lift along the dotted arc. They can clear a block. Only the landing matters."
	],
	"make_room": [
		"Yıldıza bağlanmak için dönüş alanı gerek. Bazı paketleri geçici olarak dışarı çıkar.",
		"Make space to turn towards the star. Move some parcels outside the frame for now."
	],
	"return": ["Şimdi yıldıza giden yolu açık tutarak paketleri içeri topla.", "Fold back into the frame while keeping a path to the star."],
	"above": ["Önceki paket yıldızın hemen üstünde olmalı.", "The previous parcel must sit directly above the star."],
	"below": ["Önceki paket yıldızın hemen altında olmalı.", "The previous parcel must sit directly below the star."],
	"west": ["Önceki paket yıldızın hemen solunda olmalı.", "The previous parcel must sit just left of the star."],
	"east": ["Önceki paket yıldızın hemen sağında olmalı.", "The previous parcel must sit just right of the star."],
	"direction": ["Bu eklem o yönde dönemez. Üzerindeki oku izle.", "This joint only turns the way its arrow points."],
	"bounds": ["İşaretli paket alanın dışına çıkıyor.", "The marked parcel would land outside the board."],
	"blocked": ["Çarpı işaretli hücreye paket bırakamazsın.", "A parcel cannot land on a crossed-out tile."],
	"overlap": ["İki paket aynı yere iniyor. Başka bir eklem dene.", "Two parcels would land together. Try another joint."],
	"save_error": ["İlerleme cihaza kaydedilemedi.", "Could not save on this device."],
	"done": ["Teslim edildi!", "Delivered!"],
	"all_done": ["%d teslimat tamam!", "All %d delivered!"],
	"next": ["Sonraki bölüm", "Next level"],
	"replay": ["Tekrar oyna", "Play again"],
	"home": ["Ana menü", "Main menu"],
	"goal": [
		"Tüm paketleri yeşil çerçeveye sığdır. Boş yer kalabilir. Kilitli ilk paket sabittir.",
		"Fit every parcel in the green frame. Gaps are fine. The first parcel is fixed."
	],
	"joint_rule": [
		"Sarı ekleme veya numarasına dokun. Sonraki paketler, önceki paketin çevresinde 90° döner.",
		"Tap a yellow joint or its number. All parcels after it turn 90° around the preceding parcel."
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
		"Yıldızlı son paketi yıldızlı yuvaya getir. İpucu bir hamle önerir. İstediğin kadar kullan.",
		"Fit the starred parcel on the star. Hint suggests a move for free, as often as you like."
	],
	"entry_rule": [
		"Düz ok son bağlantıyı gösterir. Sondan bir önceki paket okun olduğu hücrede durmalı.",
		"A straight arrow shows the last link. The second-to-last parcel must sit on the arrow tile."
	],
	"ok": ["Anladım", "Got it"],
	"credits": ["Lisanslar", "Licenses"],
	"page": ["Sayfa %d / %d", "Page %d / %d"],
}

var language := "tr"


func t(key: String) -> String:
	return COPY[key][0 if language == "tr" else 1]
