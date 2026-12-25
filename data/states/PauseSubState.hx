import funkin.backend.MusicBeatTransition;

function postCreate() {
	if (selectCall == null) {
		selectCall = (e) -> {
			if (e.name == 'Exit to menu') {
				MusicBeatTransition.script = 'data/states/StickerTransition';
			}
		}
	}
}
