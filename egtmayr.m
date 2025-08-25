%% 1) Klasör ve Dosyaları Oku
mainFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';
imageFiles = dir(fullfile(mainFolder, '*.jpg'));
imagePaths = fullfile({imageFiles.folder}, {imageFiles.name})';

%% 2) YOLO Normalleştirilmiş Etiketleri Oku ve Piksele Çevir
validImages = {};
validBoxes  = {};

for i = 1:numel(imagePaths)
    imgPath = imagePaths{i};
    [~, name, ~] = fileparts(imgPath);
    txtPath = fullfile(mainFolder, [name, '.txt']);
    if ~isfile(txtPath), continue; end
    
    % YOLO format: [class, xCenterNorm, yCenterNorm, wNorm, hNorm]
    M = readmatrix(txtPath);
    if size(M,2) ~= 5, continue; end
    
    I = imread(imgPath);
    [H,W,~] = size(I);
    
    % Normalized → piksel dönüşümü
    xC = M(:,2) * W;
    yC = M(:,3) * H;
    wP = M(:,4) * W;
    hP = M(:,5) * H;
    % Köşe noktalarına çevir: [x y w h]
    x1 = xC - wP/2;
    y1 = yC - hP/2;
    bboxes = [x1, y1, wP, hP];
    
    validImages{end+1,1} = imgPath;
    validBoxes{end+1,1}  = bboxes;
end

fprintf('Eşleşen örnek sayısı (piksel formatında): %d\n', numel(validImages));

%% 3) Geçerli Kutuları Sınır İçinde Tut
cleanImages = {};
cleanBoxes  = {};

for i = 1:numel(validImages)
    I = imread(validImages{i});
    [H,W,~] = size(I);
    b = validBoxes{i};
    
    vb = [];
    for j = 1:size(b,1)
        x = b(j,1); y = b(j,2);
        wP = b(j,3); hP = b(j,4);
        if wP>0 && hP>0 && x>=1 && y>=1 && (x+wP-1)<=W && (y+hP-1)<=H
            vb(end+1,:) = [x y wP hP];
        end
    end
    
    if ~isempty(vb)
        cleanImages{end+1,1} = validImages{i};
        cleanBoxes{end+1,1}  = vb;
    end
end

fprintf('Filtrelenmiş temiz örnek sayısı: %d\n', numel(cleanImages));

%% 4) Datastore’u Oluştur
T = table( ...
    string(cleanImages), ...
    cleanBoxes, ...
    'VariableNames', {'imageFilename','Box'} ...
);

imdsClean    = imageDatastore(T.imageFilename);
bldsClean    = boxLabelDatastore(table(T.Box,'VariableNames',{'Box'}));
trainingDataClean = combine(imdsClean, bldsClean);

%% 5) YOLOv2 Modeli Oluştur ve Eğit
inputSize   = [416 416 3];
anchorBoxes = [32 32; 64 64; 128 128; 256 256];
numClasses  = 1;

net          = resnet50;
featureLayer = 'activation_40_relu';

lgraph = yolov2Layers( ...
    inputSize, ...
    numClasses, ...
    anchorBoxes, ...
    net, ...
    featureLayer ...
);

options = trainingOptions('sgdm', ...
    'InitialLearnRate',1e-4, ...
    'MaxEpochs',30, ...
    'MiniBatchSize',4, ...
    'Shuffle','every-epoch', ...
    'Verbose',true, ...
    'Plots','training-progress');

detector = trainYOLOv2ObjectDetector(trainingDataClean, lgraph, options);
