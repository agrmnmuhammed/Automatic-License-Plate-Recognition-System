%% detectAndReadPlate_FixOCR.m
% YOLOv2 + OCR ile araç plakası tespiti ve karakter tanıma
clear; close all; clc;

%% 1) Eğitilmiş dedektörü yükle
if ~exist('detector', 'var')
    load('yolov2PlateDetector.mat', 'detector');
end

%% 2) Görüntü seçimi
[filename, pathname] = uigetfile( ...
    {'*.jpg','JPEG Dosyaları (*.jpg)'; ...
     '*.png','PNG Dosyaları (*.png)'}, ...
    'Plaka için görüntü seçin');

if isequal(filename, 0)
    disp('❌ Görüntü seçilmedi. Çıkılıyor...');
    return;
end

Iorig = imread(fullfile(pathname, filename));

%% 3) YOLOv2 ile plaka tespiti
[bboxes, scores, ~] = detect(detector, Iorig, 'MiniBatchSize', 4);
thresh = 0.5;
valid = scores > thresh;
bboxes = bboxes(valid, :);
scores = scores(valid);

if isempty(bboxes)
    figure; imshow(Iorig); title('❌ Plaka bulunamadı');
    return;
end

%% 4) En güvenilir kutuyu seç
[~, idx] = max(scores);
plateBox = bboxes(idx, :);

%% 5) Kutuyu çiz ve göster
Iannotated = insertObjectAnnotation(Iorig, 'rectangle', plateBox, scores(idx));
figure('Name', 'Tespit Edilen Plaka'); imshow(Iannotated);

%% 6) Plaka bölgesini kırp ve göster
plateRGB = imcrop(Iorig, plateBox);
figure('Name', 'Kırpılmış Plaka'); imshow(plateRGB);

%% 7) Görüntü iyileştirme (gece/düşük ışık için)
if size(plateRGB, 3) == 3
    plateGray = rgb2gray(plateRGB);
else
    plateGray = plateRGB;
end

plateGray = imresize(plateGray, 2);               % Büyüt
plateGray = adapthisteq(plateGray);               % Kontrast artır
plateGray = im2double(plateGray).^0.5;            % Gamma düzeltme
plateGray = im2uint8(plateGray);
plateGray = medfilt2(plateGray, [3 3]);           % Gürültü azalt
bw = imbinarize(plateGray);                       % Siyah-beyaz dönüşüm

%% 8) OCR işlemi (sadece harf ve rakam karakterleri)
ocrResults = ocr(bw, 'CharacterSet', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789');

%% 9) Karakterleri ve konumlarını al  %%geçersizleri yok azalt
charBoxes = ocrResults.CharacterBoundingBoxes;
charText = cellstr(ocrResults.Text(:));

% Geçersiz (boş veya sadece boşluk) karakterleri filtrele
validIdx = ~cellfun(@isempty, charText) & ...
           ~cellfun(@(c) all(isspace(c)), charText);

charBoxes = charBoxes(validIdx, :);
charText = charText(validIdx);

%% 10) Soldan sağa sırala
[~, sortIdx] = sort(charBoxes(:,1));
charBoxes = charBoxes(sortIdx, :);
charText = charText(sortIdx);

%% 11) Metni birleştir
plateText = upper(strjoin(charText', ''));
plateText = regexprep(plateText, '[^A-Z0-9]', '');

if isempty(plateText)
    plateText = 'Bulunamadi';
end

%% 12) OCR sonucu görsel olarak göster
ocrImage = insertObjectAnnotation(plateGray, 'rectangle', charBoxes, charText);
figure('Name', 'OCR Tanıma Sonucu'); imshow(ocrImage);

%% 13) Komut penceresine yaz
fprintf('\n✅ Tespit edilen plaka: %s\n', plateText);
