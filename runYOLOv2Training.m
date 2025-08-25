% Eğitim verilerini tutacak tabloyu başlatıyoruz
trainingData = table;  

for i = 1:numImages
    % Görseli oku
    img = imread(imagePaths{i});
    imshow(img);
    title(['Görsel: ', num2str(i)]);

    % Bu görsele ait bounding box'ları ve etiketleri al
    currentBboxes = bboxes{i};  % Bounding box'ları al
    currentLabels = labels{i};  % Etiketleri al
    
    % Her bounding box için etiketini tabloya ekleyelim
    for j = 1:numel(currentLabels)
        % Bounding box'ı doğrudan alıyoruz
        currentBBox = currentBboxes;  
        % Etiketi hücre dizisine çeviriyoruz
        currentLabel = {currentLabels{j}};    % Hücre dizisi formatında

        % Tabloyu bu şekilde oluşturalım
        trainingData = [trainingData; table({currentBBox}, currentLabel, 'VariableNames', {'BoundingBox', 'Label'})];
    end
end

% BoxLabelDatastore oluşturun
blds = boxLabelDatastore(trainingData);
