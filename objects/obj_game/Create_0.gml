randomize();

// Размеры и положение поля
cell_size = 56;
grid_x = 30;
grid_y = 60;

// Кнопки главного меню
menu_x = 280;
menu_w = 240;
menu_h = 50;
menu_buttons = [
    { text: "Лёгкий",  y1: 200, action: "start", level: 0,
      hint: "Ошибки видны сразу, цифры можно менять и стирать" },
    { text: "Средний", y1: 270, action: "start", level: 1,
      hint: "Цифры менять нельзя, ошибки видны только в конце игры" },
    { text: "Сложный", y1: 340, action: "start", level: 2,
      hint: "Как средний, но после 3 ошибок игра заканчивается" },
    { text: "Выйти из игры", y1: 440, action: "quit", level: -1,
      hint: "Закрыть игру" }
];

// Правая панель во время игры
panel_x = 570;
panel_w = 200;
panel_h = 44;

// Настройки уровней
level_names = ["Лёгкий", "Средний", "Сложный"];
level_holes = [35, 45, 52];
level_rules = [
    "Ошибки видны сразу. Цифры можно менять.",
    "Цифры неизменны. Ошибки видны в конце.",
    "Цифры менять нельзя. 3 ошибки - конец игры. Ошибки видны только в конце."
];
max_mistakes = 3;

// Состояние игры: "menu" - главное меню, "play" - игра
state = "menu";
level = 0;
finished = false;
status_text = "";
elapsed = 0;
selected = -1;

// ---------- Методы ----------

// Начало новой игры на выбранном уровне
start_game = function(_level)
{
    level = _level;

    solution = array_create(81, 0);
    solve_board(solution);                      // полное случайное поле

    puzzle = array_create(81, 0);
    array_copy(puzzle, 0, solution, 0, 81);
    make_puzzle(puzzle, level_holes[level]);    // убираю цифры

    board = array_create(81, 0);
    array_copy(board, 0, puzzle, 0, 81);        // поле игрока

    selected = -1;
    elapsed = 0;
    finished = false;
    status_text = "";

    // История изменений для отмены ходов
    move_history = [];

    // Три подсказки на каждую новую игру
    hints_left = 3;
    state = "play";
};

// Сколько цифр игрок поставил неверно
count_mistakes = function()
{
    var _n = 0;
    for (var i = 0; i < 81; i++)
    {
        if (puzzle[i] == 0 && board[i] != 0 && board[i] != solution[i]) _n++;
    }
    return _n;
};

// Сколько клеток ещё пустых
count_empty = function()
{
    var _n = 0;
    for (var i = 0; i < 81; i++)
    {
        if (board[i] == 0) _n++;
    }
    return _n;
};

// Завершение игры. Причины: "solved", "early", "fail", "win", "full"
finish_game = function(_reason)
{
    finished = true;
    var _m = count_mistakes();

    switch (_reason)
    {
        case "solved":
            status_text = "Решение показано";
            break;
        case "early":
            status_text = "Игра завершена досрочно. Ошибок: " + string(_m);
            break;
        case "fail":
            status_text = "Лимит ошибок исчерпан: " + string(_m) + ". Игра окончена";
            break;
        default:
            if (_m == 0) status_text = "Победа!";
            else status_text = "Поле заполнено. Ошибок: " + string(_m);
            break;
    }
};

// Кнопки правой панели (зависят от уровня и от того, закончена ли игра)
get_game_buttons = function()
{
    var _list = [];
    if (finished)
    {
        array_push(_list, { text: "В меню", y1: 360, action: "menu" });
    }
    else
    {
        if (level <= 1) array_push(_list, { text: "Отменить ход", y1: 220, action: "undo" });
        array_push(_list, { text: "Подсказка (" + string(hints_left) + ")", y1: 275, action: "hint" });
        if (level == 0) array_push(_list, { text: "Решить", y1: 330, action: "solve" });
        array_push(_list, { text: "Завершить игру", y1: 385, action: "finish" });
    }
    return _list;
};

// Рисует кнопку, при наведении мыши она темнеет
draw_menu_button = function(_x, _y, _w, _h, _text)
{
    var _hover = point_in_rectangle(mouse_x, mouse_y, _x, _y, _x + _w, _y + _h);
    draw_set_color(_hover ? make_color_rgb(200, 215, 235) : make_color_rgb(222, 230, 242));
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_color(make_color_rgb(120, 135, 160));
    draw_rectangle(_x, _y, _x + _w, _y + _h, true);
    draw_set_color(c_black);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _text);
};