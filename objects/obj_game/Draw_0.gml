draw_set_font(fnt_main);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);

// Светло-серый фон меню и игры
draw_set_color(make_color_rgb(228, 228, 228));
draw_rectangle(0, 0, room_width, room_height, false);

// ---------- Главное меню ----------
if (state == "menu")
{
    var _hint = "";

    draw_set_color(c_black);
    draw_text(room_width / 2, 90, "СУДОКУ");
    draw_text(room_width / 2, 140, "Выберите уровень сложности");

    for (var i = 0; i < array_length(menu_buttons); i++)
    {
        var _b = menu_buttons[i];
        draw_menu_button(menu_x, _b.y1, menu_w, menu_h, _b.text);

        if (point_in_rectangle(mouse_x, mouse_y, menu_x, _b.y1,
                               menu_x + menu_w, _b.y1 + menu_h))
        {
            _hint = _b.hint;
        }
    }

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_dkgray);
    draw_text_ext(room_width / 2, 530, _hint, 24, 700);
    exit;
}

// ---------- Игра ----------

// Клетки и цифры
for (var i = 0; i < 81; i++)
{
    var _x = grid_x + (i mod 9) * cell_size;
    var _y = grid_y + (i div 9) * cell_size;

    // Фон клетки: блоки 3x3 чередуются белым и серым (шахматный порядок)
    var _shaded = ((((i mod 9) div 3) + ((i div 9) div 3)) mod 2) == 1;
    draw_set_color(_shaded ? make_color_rgb(205, 205, 205) : c_white);
    draw_rectangle(_x, _y, _x + cell_size, _y + cell_size, false);

    // Полупрозрачная подсветка: выбранная клетка сильнее, её строка и столбец слабее
    if (selected != -1)
    {
        var _alpha = 0;
        if (i == selected) _alpha = 0.45;
        else if ((i mod 9) == (selected mod 9) || (i div 9) == (selected div 9)) _alpha = 0.15;

        if (_alpha > 0)
        {
            draw_set_alpha(_alpha);
            draw_set_color(make_color_rgb(70, 140, 255));
            draw_rectangle(_x, _y, _x + cell_size, _y + cell_size, false);
            draw_set_alpha(1);
        }
    }

    // Тонкая рамка клетки
    draw_set_color(make_color_rgb(160, 160, 160));
    draw_rectangle(_x, _y, _x + cell_size, _y + cell_size, true);

    if (board[i] != 0)
    {
        if (puzzle[i] != 0)
        {
            draw_set_color(c_black);                    // исходная цифра
        }
        else if (level == 0 || finished)
        {
            // правильность показываем на лёгком уровне или после конца игры
            if (board[i] == solution[i]) draw_set_color(level == 0 ? c_blue : c_green);
            else                         draw_set_color(c_red);
        }
        else
        {
            draw_set_color(c_blue);                     // нейтральный цвет, без подсказки
        }

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_text(_x + cell_size / 2, _y + cell_size / 2, string(board[i]));
    }
}

// Жирные линии квадратов 3x3
draw_set_color(c_black);
for (var k = 0; k <= 9; k += 3)
{
    var _pos = k * cell_size;
    draw_line_width(grid_x + _pos, grid_y, grid_x + _pos, grid_y + 9 * cell_size, 3);
    draw_line_width(grid_x, grid_y + _pos, grid_x + 9 * cell_size, grid_y + _pos, 3);
}

// Заголовок, уровень и таймер
var _total = floor(elapsed);
var _min = _total div 60;
var _sec = _total mod 60;
var _zero = (_sec < 10) ? "0" : "";
var _cx = panel_x + panel_w / 2;

draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(c_black);
draw_text(grid_x + 4.5 * cell_size, 30, "СУДОКУ");
draw_text(_cx, 60, "Уровень: " + level_names[level]);
draw_text(_cx, 95, "Время: " + string(_min) + ":" + _zero + string(_sec));

// Правила уровня
draw_set_valign(fa_top);
draw_set_color(c_dkgray);
draw_text_ext(_cx, 135, level_rules[level], 24, panel_w + 20);

// Кнопки правой панели
var _buttons = get_game_buttons();
for (var i = 0; i < array_length(_buttons); i++)
{
    var _b = _buttons[i];
    draw_menu_button(panel_x, _b.y1, panel_w, panel_h, _b.text);
}

// Сообщение о результате
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_black);
draw_text_ext(_cx, 455, status_text, 24, panel_w + 20);