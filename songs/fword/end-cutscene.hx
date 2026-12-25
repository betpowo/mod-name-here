function create() {
    var idiot = stateScripts.importScript('data/scripts/comic-placeholder');
    idiot.callOne('setImages', 'outro-');
    FlxG.camera.visible = false;
    PlayState.instance.camHUD.visible = false;
    var music = idiot.get('music');
    idiot.set('onChange', function (a) {
        switch (a) {
            case 0:
                music.pause();
                music.volume = 0;
                FlxG.sound.play(Paths.sound('dialogue/next'));
            case 1:
                music.play();
                music.volume = Options.volumeMusic * 8.8; // 8 like week 8 like the week that will Never come out
                music.pitch = 12.302026; // seem familiar?
        }
    });
}