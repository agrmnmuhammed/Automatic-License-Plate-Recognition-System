% Görsellerin ve etiketlerin bulunduğu klasör
imageFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';

% Görsellerin .jpg ve etiketlerin .txt dosyalarını alalım
imageFiles = dir(fullfile(imageFolder, '*.jpg'));  % .jpg dosyaları
labelFiles = dir(fullfile(imageFolder, '*.txt'));  % .txt dosyaları

% Görseller ve etiketlerin eşleşmesini sağla
imageFilenames = {imageFiles.name};  % Görsel dosya adlarını bir hücre dizisine al
labelFilenames = {labelFiles.name};  % Etiket dosya adlarını bir hücre dizisine al

% Eşleşmeleri kontrol et ve eğitim verisini oluştur
imagePaths = fullfile(imageFolder, imageFilenames);
labelPaths = fullfile(imageFolder, labelFilenames);

% Görsellerin ve etiketlerin eşleşmesini sağlayalım
matchingData = table(imagePaths', labelPaths', 'VariableNames', {'ImageFilename', 'LabelFilename'});

% Veriyi trainingData olarak atayalım
trainingData = matchingData;

% İlk 5 satırı görüntüleyelim
disp(trainingData(1:5, :));
