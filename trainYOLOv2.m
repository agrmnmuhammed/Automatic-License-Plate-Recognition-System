%% 0. Ayarlar ve Yol Tanımları
% Görüntülerin ve etiketlerin bulunduğu ana dizin
dataDir = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';  % Kendi yolunu yaz

% Görüntü boyutlandırma
inputSize    = [608 608 3];  % YOLOv2 için kullandığımız giriş boyutu
className    = "plate";      % Tek sınıfımız plaka
numAnchors   = 3;            % Anchor sayısı

% Eğitim seçenekleri
options = trainingOptions('sgdm', ...
    'InitialLearnRate',1e-3, ...
    'MaxEpochs',30, ...
    'MiniBatchSize',8, ...
    'Shuffle','every-epoch', ...
    'Verbose',true, ...
    'VerboseFrequency',20, ...
    'CheckpointPath',tempdir, ...
    'Plots','training-progress');

%% 1. Görüntü ve Etiket Dosyalarını Oku, trainingData Tablosunu Oluştur
imageFiles = dir(fullfile(dataDir,'*.jpg'));
labelFiles = dir(fullfile(dataDir,'*.txt'));

% İlk tablo: resim ve txt yolları
trainingData = table();
for i = 1:numel(imageFiles)
    imgName = imageFiles(i).name;
    lblName = replace(imgName, '.jpg', '.txt');
    if ismember(lblName,{labelFiles.name})
        trainingData = [trainingData
            table( ...
              {fullfile(dataDir,imgName)}, ...
              {fullfile(dataDir,lblName)}, ...
              'VariableNames',{'imageFilename','labelFilename'} )];
    end
end

%% 2. TXT Dosyalarından Bounding‐Box Verilerini Çıkar
numImages = height(trainingData);
bboxData   = cell(numImages,1);

for i = 1:numImages
    % TXT dosyasını oku (YOLO normalize formatı: class x_ctr y_ctr w h)
    txtPath = trainingData.labelFilename{i};
    fid     = fopen(txtPath,'r');
    raw     = textscan(fid,'%f %f %f %f %f');
    fclose(fid);
    
    if isempty(raw{1})
        bboxData{i} = zeros(0,4);
        continue
    end
    
    x_ctr = raw{2};  y_ctr = raw{3};
    w_n   = raw{4};  h_n   = raw{5};
    
    % Normalize edilmişden mutlak koordinata çevir
    imgW = inputSize(2);  
    imgH = inputSize(1);
    x_min    = (x_ctr - w_n/2) * imgW;
    y_min    = (y_ctr - h_n/2) * imgH;
    w_abs    = w_n * imgW;
    h_abs    = h_n * imgH;
    
    bboxData{i} = [x_min, y_min, w_abs, h_abs];
end

% detData tablosu: imageFilename + plate sütunu
detData = table( ...
    trainingData.imageFilename, ...
    bboxData, ...
    'VariableNames',{'imageFilename','plate'} );

%% 3. groundTruth Nesnesi Oluştur
% groundTruth fonksiyonu: (resim yolları, hücre dizisinde bbox dizileri)
gTruth = groundTruth(detData.imageFilename, bboxData);

%% 4. objectDetectorTrainingData ile Datastore’a Çevir
odTD = objectDetectorTrainingData(gTruth, 'IncludeSubfolders', false);

%% 5. Anchor Box’ları Tahmin Et ve YOLOv2 Ağını Oluştur
[anchorBoxes, meanIoU] = estimateAnchorBoxes(odTD, numAnchors);

% Backbone olarak resnet18 kullanıyoruz; istersen 'resnet50' veya 'squeezenet'
lgraph = yolov2Layers(inputSize, cellstr(className), anchorBoxes, 'resnet18');

%% 6. Datastore’ları Oluştur ve Birleştir
imdsTrain = imageDatastore(detData.imageFilename, ...
    'ReadFcn',@(x)imresize(imread(x),inputSize(1:2)));

bldsTrain = boxLabelDatastore(odTD);

trainingDataCombined = combine(imdsTrain, bldsTrain);

%% 7. YOLOv2 Modelini Eğit
[detector, info] = trainYOLOv2ObjectDetector( ...
    trainingDataCombined, lgraph, options);

%% 8. Eğitilmiş Modeli Kaydet
save('detector.mat','detector','info','anchorBoxes');

disp('Eğitim tamamlandı ve detector.mat kaydedildi.');
