// ---------- Главное меню ----------
if (state == "menu")
{
    if (mouse_check_button_pressed(mb_left))
    {
        for (var i = 0; i < array_length(menu_buttons); i++)
        {
            var _b = menu_buttons[i];
            if (point_in_rectangle(mouse_x, mouse_y, menu_x, _b.y1,
                                   menu_x + menu_w, _b.y1 + menu_h))
            {
                if (_b.action == "quit") game_end();
                else start_game(_b.level);
                exit;
            }
        }
    }
    exit;
}

// ---------- Игра ----------
if (!finished) elapsed += delta_time / 1000000;

if (mouse_check_button_pressed(mb_left))
{
    // Кнопки правой панели
    var _buttons = get_game_buttons();
    for (var i = 0; i < array_length(_buttons); i++)
    {
        var _b = _buttons[i];
        if (point_in_rectangle(mouse_x, mouse_y, panel_x, _b.y1,
                               panel_x + panel_w, _b.y1 + panel_h))
        {
            switch (_b.action)
            {
                case "undo":
                    if (level <= 1 && array_length(move_history) > 0)
                    {
                        var _last = array_pop(move_history);
                        board[_last.index] = _last.old_value;
                        status_text = "Последний ход отменён";
                    }
                    else if (level <= 1)
                    {
                        status_text = "Нет ходов для отмены";
                    }
                    break;

                case "hint":
                    if (hints_left > 0)
                    {
                        var _hint_cell = selected;
                        if (_hint_cell == -1 || puzzle[_hint_cell] != 0 || board[_hint_cell] != 0)
                        {
                            _hint_cell = -1;
                            for (var h = 0; h < 81; h++)
                            {
                                if (puzzle[h] == 0 && board[h] == 0)
                                {
                                    _hint_cell = h;
                                    break;
                                }
                            }
                        }

                        if (_hint_cell != -1)
                        {
                            array_push(move_history, { index: _hint_cell, old_value: board[_hint_cell] });
                            board[_hint_cell] = solution[_hint_cell];
                            selected = _hint_cell;
                            hints_left--;
                            status_text = "Подсказка использована.";

                            if (array_equals(board, solution)) finish_game("win");
                            else if (level >= 1 && count_empty() == 0) finish_game("full");
                        }
                        else
                        {
                            status_text = "Свободных клеток не осталось";
                        }
                    }
                    else
                    {
                        status_text = "Подсказки закончились";
                    }
                    break;

                case "solve":
                    array_copy(board, 0, solution, 0, 81);
                    finish_game("solved");
                    break;
                case "finish":
                    finish_game("early");
                    break;
                case "menu":
                    state = "menu";
                    break;
            }
            exit;
        }
    }

    // Выбор клетки
    var _col = floor((mouse_x - grid_x) / cell_size);
    var _row = floor((mouse_y - grid_y) / cell_size);
    if (_col >= 0 && _col < 9 && _row >= 0 && _row < 9)
    {
        selected = _row * 9 + _col;
    }
}

if (finished || selected == -1) exit;

// Перемещение стрелками
if (keyboard_check_pressed(vk_left)  && selected mod 9 > 0) selected -= 1;
if (keyboard_check_pressed(vk_right) && selected mod 9 < 8) selected += 1;
if (keyboard_check_pressed(vk_up)    && selected >= 9)      selected -= 9;
if (keyboard_check_pressed(vk_down)  && selected < 72)      selected += 9;

// Исходные цифры менять нельзя
if (puzzle[selected] != 0) exit;

// На среднем и сложном уровне поставленную цифру менять и стирать нельзя
if (level >= 1 && board[selected] != 0) exit;

// Ввод цифры
for (var n = 1; n <= 9 && !finished; n++)
{
    if (keyboard_check_pressed(ord(string(n))) || keyboard_check_pressed(vk_numpad0 + n))
    {
        array_push(move_history, { index: selected, old_value: board[selected] });
		status_text = "";
        board[selected] = n;

        if (level == 0)
        {
            // Лёгкий: победа, когда поле совпало с решением
            if (array_equals(board, solution)) finish_game("win");
        }
        else
        {
            // Сложный: лимит ошибок
            if (level == 2 && count_mistakes() >= max_mistakes) finish_game("fail");
            // Средний и сложный: поле заполнено - игра закончена
            else if (count_empty() == 0) finish_game("full");
        }
    }
}

// Стирание (только на лёгком уровне)
if (!finished && level == 0 &&
    (keyboard_check_pressed(vk_backspace) || keyboard_check_pressed(vk_delete)))
{
    if (board[selected] != 0)
    {
        array_push(move_history, { index: selected, old_value: board[selected] });
        board[selected] = 0;
    }
}