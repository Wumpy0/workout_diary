String formatSetNumber(num value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',');
