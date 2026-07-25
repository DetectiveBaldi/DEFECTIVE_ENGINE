package game.levels;

import haxe.ds.ArraySort;

import flixel.FlxG;

import data.Chart.NoteData;

class TestL extends LevelL
{
    override function create():Void
    {
        super.create();

        gameCamBopStrength = 0.0;
    }

    override function loadChart():Void
    {
        super.loadChart();

        chart.scrollSpeed = 1.0;

        for (i in 0 ... chart.notes.length)
        {
            var note:NoteData = chart.notes[i];

            if (i > 23.0 && i < 40.0)
                note.direction = FlxG.random.int(0, 8);

            if (i > 39.0 && i < 116.0)
                note.direction = FlxG.random.int(0, 5);

            if (i > 177.0 && i < 234.0)
                note.direction = FlxG.random.int(0, 11);

            if (i > 308.0 && i < 432.0)
                note.direction = FlxG.random.int(0, 8);

            if (i > 431.0)
                note.direction = FlxG.random.int(0, 17);
        }

        chart.notes.insert(1, ({time: 0.0, direction: 2, length: conductor.measureLength, lane: 1,
            kind: {type: "", altAnimation: false, noAnimation: false, specSing: false, charIds: null}}));

        ArraySort.sort(chart.notes, sortNoteData);
    }

    override function stepHit(step:Int):Void
    {
        super.stepHit(step);

        if (step == 192)
            changeKeyCount(9);

        if (step == 256)
            changeKeyCount(6);

        if (step == 384)
            changeKeyCount(4);

        if (step == 512)
            changeKeyCount(12);

        if (step == 640)
            changeKeyCount(4);

        if (step == 768)
            changeKeyCount(9);

        if (step == 896)
            changeKeyCount(20);
    } 

    public function changeKeyCount(keyCount:Int):Int
    {
        oppStrumline.setKeyCount(keyCount);

        playField.setOppStrumlinePos(keyCount);

        plrStrumline.setKeyCount(keyCount);
        
        playField.setPlrStrumlinePos(keyCount);
        
        return keyCount;
    }
}