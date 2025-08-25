% Görsel ve etiketlerin bulunduğu klasör yolu
imageFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';

% Görselleri ve etiketleri okuma
imds = imageDatastore(imageFolder, 'FileExtensions', '.jpg');  % Görseller
labels = cell(numel(imds.Files), 1);  % Etiketler için hücre dizisi

% Her görsel için etiket dosyasını al ve kutu koordinatlarını çıkart
for i = 1:numel(imds.Files)
    % Görsel dosyasının ismini al
    [~, imageName, ~] = fileparts(imds.Files{i});
    
    % Aynı isimdeki etiket dosyasını oluştur (txt uzantılı)
    labelFile = fullfile(imageFolder, [imageName, '.txt']);
    
    if isfile(labelFile)
        % Etiket dosyasını oku
        labels{i} = readLabels(labelFile);  % Etiket dosyasını okuyalım
    else
        labels{i} = [];  % Etiket dosyası yoksa boş bırak
        warning('Etiket dosyası bulunamadı: %s', labelFile);
    end
end

% Kutu koordinatlarını uygun formata dönüştür
bboxes = cell(numel(imds.Files), 1);

for i = 1:numel(imds.Files)
    if ~isempty(labels{i})
        % Etiket dosyasından kutu koordinatlarını al
        bboxes{i} = labels{i}{:, 1:4};  % Kutu koordinatları (x, y, genişlik, yükseklik)
    else
        bboxes{i} = [];  % Eğer etiket yoksa boş bırak
    end
end

% Box Label Datastore oluşturma
blds = boxLabelDatastore(bboxes);

% Görsel dosyaları ve etiketleri birleştir
trainingData = combine(imds, blds);
