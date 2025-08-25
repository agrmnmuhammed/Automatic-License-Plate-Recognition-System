function labels = readLabels(labelFile)
    % Etiket dosyasını oku
    data = readtable(labelFile, 'Delimiter', ' ', 'ReadVariableNames', false);
    
    % Sadece 4 sütun olan satırları al (X, Y, Width, Height)
    validRows = data(:,1:4);
    
    % Eğer satırda 4 sütun varsa, geçerli satırları al
    if size(validRows, 2) == 4
        labels = table(validRows{:, 1}, validRows{:, 2}, validRows{:, 3}, validRows{:, 4}, 'VariableNames', {'X', 'Y', 'Width', 'Height'});
    else
        labels = table([], [], [], [], 'VariableNames', {'X', 'Y', 'Width', 'Height'});
    end
end
