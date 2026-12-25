function create() {
    var idiot = stateScripts.importScript('data/scripts/comic-placeholder');
    idiot.callOne('setImages', 'intro-');
    idiot.set('timeToReturn', 0.3);

    var music = idiot.get('music');
    idiot.set('onChange', function (a) {
        switch (a) {
            case 5:
                music.stop();
                FlxG.sound.play(Paths.sound('deltaruneExplosion')).pitch = 0.35;
            case 6:
                music.loadEmbedded(Paths.music('sprunki-type-beat-evil'));
                music.play();
                music.volume = 0;
                music.fadeIn(10, 0, Options.volumeMusic * 0.7);
        }
    });
}