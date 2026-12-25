// Поле хранится как массив из 81 элемента. 0 означает пустую клетку.
// Номер клетки = строка * 9 + столбец.

// Можно ли поставить цифру _num в клетку _index
function can_place(_board, _index, _num)
{
    var _row = _index div 9;
    var _col = _index mod 9;

    // Проверка строки и столбца
    for (var i = 0; i < 9; i++)
    {
        if (_board[_row * 9 + i] == _num) return false;
        if (_board[i * 9 + _col] == _num) return false;
    }

    // Проверка квадрата 3x3
    var _box_row = (_row div 3) * 3;
    var _box_col = (_col div 3) * 3;
    for (var r = _box_row; r < _box_row + 3; r++)
    {
        for (var c = _box_col; c < _box_col + 3; c++)
        {
            if (_board[r * 9 + c] == _num) return false;
        }
    }
    return true;
}

// Ищет пустую клетку с наименьшим числом вариантов (ускоряет перебор).
// Возвращает -1, если пустых клеток нет.
function find_best_cell(_board)
{
    var _best = -1;
    var _best_count = 10;

    for (var i = 0; i < 81; i++)
    {
        if (_board[i] != 0) continue;

        var _count = 0;
        for (var n = 1; n <= 9; n++)
        {
            if (can_place(_board, i, n)) _count++;
        }

        if (_count < _best_count)
        {
            _best = i;
            _best_count = _count;
        }
    }
    return _best;
}

// Решение поиском с возвратом (backtracking).
// Цифры пробуются в случайном порядке, поэтому поле каждый раз разное.
function solve_board(_board)
{
    var _index = find_best_cell(_board);
    if (_index == -1) return true;      // всё заполнено

    var _digits = array_shuffle([1, 2, 3, 4, 5, 6, 7, 8, 9]);
    for (var i = 0; i < 9; i++)
    {
        var _num = _digits[i];
        if (can_place(_board, _index, _num))
        {
            _board[@ _index] = _num;
            if (solve_board(_board)) return true;
            _board[@ _index] = 0;       // возврат
        }
    }
    return false;
}

// Считает количество решений, но не больше _limit
function count_solutions(_board, _limit)
{
    var _index = find_best_cell(_board);
    if (_index == -1) return 1;

    var _total = 0;
    for (var n = 1; n <= 9; n++)
    {
        if (can_place(_board, _index, n))
        {
            _board[@ _index] = n;
            _total += count_solutions(_board, _limit - _total);
            _board[@ _index] = 0;
            if (_total >= _limit) break;
        }
    }
    return _total;
}

// Убирает до _holes цифр так, чтобы решение оставалось единственным
function make_puzzle(_board, _holes)
{
    var _order = array_create(81, 0);
    for (var i = 0; i < 81; i++) _order[i] = i;
    _order = array_shuffle(_order);

    var _removed = 0;
    for (var i = 0; i < 81 && _removed < _holes; i++)
    {
        var _index = _order[i];
        var _backup = _board[_index];
        _board[@ _index] = 0;

        if (count_solutions(_board, 2) == 1)
        {
            _removed++;
        }
        else
        {
            _board[@ _index] = _backup;
        }
    }
}