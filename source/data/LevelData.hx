package data;

using StringTools;

@:structInit
class LevelData
{
    public static var list:Array<LevelData> = new Array<LevelData>();

    public var week:WeekData;

    public var name:String;

    var _difficulty:String;

    public var difficulty(get, set):String;

    @:noCompletion
    function get_difficulty():String
    {
        return week?.difficulty ?? _difficulty;
    }

    @:noCompletion
    function set_difficulty(difficulty:String):String
    {
        _difficulty = difficulty;

        return difficulty;
    }

    public function new(week:WeekData, name:String):Void
    {
        this.week = week;

        this.name = name;

        difficulty = "Normal";
    }

    public function getFileName():String
    {
        var split:Array<String> = name.split(" ");

        for (i in 1 ... split.length)
        {
            var s:String = split[i];

            split[i] = s.charAt(0).toUpperCase();
        }

        return '${split.join("")}L';
    }

    public function getClassPath():String
    {
        var path:String = "game.levels";

        if (week != null)
            path += '.${week.getClassPath()}';

        if (difficulty != "Normal")
            path += '.diff_${difficulty.toLowerCase()}';

        path += '.${getFileName()}';

        return path;
    }

    public function getFilePath(sep:String = "/"):String
    {
        var path:String = "game/levels";

        if (week != null)
            path += '/${week.getClassPath()}';

        path += '/${name}';

        return path.replace("/", sep);
    }
}