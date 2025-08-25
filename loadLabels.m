% Etiket dosyalarının bulunduğu klasör
labelFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';  % Etiketler klasörünün yolu

% Etiket dosyalarının isimlerini alalım
labelFiles = dir(fullfile(labelFolder, '*.txt'));  % Klasördeki tüm .txt dosyalarını alalım

% Etiketleri saklamak için bir hücre dizisi oluşturuyoruz
labels = cell(numel(labelFiles), 1);

% Her bir etiket dosyasını okuyalım
for i = 1:numel(labelFiles)
    labelFile = fullfile(labelFolder, labelFiles(i).name);  % Etiket dosyasının tam yolu
    disp(['Okunan Etiket Dosyası: ', labelFile]);  % Okunan dosyayı gösterelim
    
    % Dosyadaki veriyi okuyalım (her satırda x, y, width, height değerleri olduğunu varsayıyoruz)
    labelData = readmatrix(labelFile);  % Dosyayı okuyalım
    
    % Etiket verilerini saklayalım
    labels{i} = labelData;  % Etiketleri hücre dizisine ekleyelim
end

% Etiketleri görüntüleyelim (ilk birkaç etiket)
disp(labels(1:5));
