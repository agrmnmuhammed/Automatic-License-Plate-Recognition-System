%% 1. Dosya Yollarını Ayarla
mainFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel'; % Görsel ve etiketlerin bulunduğu klasör

imageFiles = dir(fullfile(mainFolder, '*.jpg')); % .jpg dosyalarını al
labelFiles = dir(fullfile(mainFolder, '*.txt')); % .txt dosyalarını al

imagePaths = fullfile({imageFiles.folder}, {imageFiles.name}); % Görsel dosyalarının yolu
labelPaths = fullfile({labelFiles.folder}, {labelFiles.name}); % Etiket dosyalarının yolu

%% 2. Görselleri ve Etiketleri Kontrol Et
if isempty(imagePaths) || isempty(labelPaths)
    error('Görsel veya etiket dosyaları bulunamadı!');
end

disp(['Toplam ', num2str(numel(imagePaths)), ' görsel ve ', num2str(numel(labelPaths)), ' etiket bulundu.']);

%% 3. Görsel Veri Mağazasını Oluştur
imds = imageDatastore(imagePaths);

%% 4. Etiketleri Oku ve Table Formatına Dönüştür
labelsCell = {}; % Boş hücre dizisi

for i = 1:numel(labelPaths)
    labelFile = labelPaths{i};
    labelData = readmatrix(labelFile); % Etiket dosyasını oku

    % Eğer boşsa, boş kutu ekle
    if isempty(labelData)
        labelsCell{end+1,1} = zeros(0,4);
        continue;
    end

    % Eğer 5 sütun varsa (sınıf bilgisi dahil), ilk sütunu at
    if size(labelData,2) == 5
        labelData = labelData(:,2:end); % Sınıf bilgisi dışındaki 4 sütunu al
    elseif size(labelData,2) == 4
        % zaten doğru
    else
        error('Etiket formatı hatalı: %s', labelFile);
    end

    labelsCell{end+1,1} = labelData; % Her kutuyu kaydet
end

labelsTable = table(labelsCell, 'VariableNames', {'Box'}); % Etiketleri table formatına dönüştür

save('etiketler_table.mat', 'labelsTable');
disp('Etiketler başarıyla table formatında kaydedildi.');

%% 5. Etiket Veri Mağazasını Oluştur
blds = boxLabelDatastore(labelsTable);

%% 6. Görsel ve Etiketleri Birleştir
trainingData = combine(imds, blds);

%% 7. Veri Setinden Örnek Göster (İsteğe Bağlı)
data = read(trainingData);
I = data{1}; % Görüntü
bbox = data{2}; % Bounding box

figure;
imshow(I);
if ~isempty(bbox)
    for k = 1:size(bbox,1)
        rectangle('Position', bbox(k,:), 'EdgeColor', 'r', 'LineWidth', 2);
    end
end
title('Örnek Görsel ve Etiketi');

%% 8. Eğitim Ayarları ve Ağ Başlatma
% Buradan sonrasını model eğitimine göre güncelleyebilirsin.
% Mesela YOLOv2 eğitim kodu gibi.
