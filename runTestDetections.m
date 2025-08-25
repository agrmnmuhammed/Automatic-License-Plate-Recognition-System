%% runTestDetections.m
% Bu dosya, eğitim dışı test görüntülerini 'test' klasöründen okuyup
% eğitilmiş detector ile plaka tespiti yapar.
load('yolov2PlateDetector.mat','detector');

% 1) Klasörleri ayarla
mainFolder = 'C:\Users\Public\Documents\matlabprojects\aracgorsel';
testFolder = fullfile(mainFolder, 'test');

% 2) Test görüntülerini listele
testImgs = dir(fullfile(testFolder, '*.jpg'));

% 3) Her bir görüntüde tespiti çalıştır
for k = 1:numel(testImgs)
    I = imread(fullfile(testImgs(k).folder, testImgs(k).name));

    % 4) Detect: detector workspace’te tanımlı olmalı
    [bboxes, scores, labels] = detect(detector, I, 'MiniBatchSize', 4);

    % 5) Güven eşiği uygula (örneğin 0.5)
    idx = scores > 0.5;
    bboxes = bboxes(idx, :);
    scores = scores(idx);

    % 6) Sonuçları görselleştir
    Iout = insertObjectAnnotation(I, 'rectangle', bboxes, scores);
    figure; imshow(Iout);
    title(sprintf('%s (%d detections)', testImgs(k).name, numel(bboxes)));
end
