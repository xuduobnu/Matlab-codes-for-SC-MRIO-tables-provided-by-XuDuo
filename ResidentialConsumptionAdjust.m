%% This code further adjusts the weighted RAS solved resident consumption data based on the resident consumption structure in the statistical yearbook
%% Here is an example of adjusting the consumption of urban residents in 2000
%% 1. Read Data
F = readmatrix('Final use by categories solved by RAS menthod.xlsx','2000','AF2434:BI3642');     % 1209x30
M = readmatrix('Consistency matrix and residential consumption structure.xlsx','Sheet','Consistency Matrix','Range','B2:I40');     % 39x8
S = readmatrix('Consistency matrix and residential consumption structure.xlsx','Sheet','Urban Consumption Structure','Range','B2:AE9');         % 8x30

[nRows, nProv] = size(F); 
nSector = 39;
nClass = size(M,2);
nBlocks = 31;

if nRows ~= nSector * nBlocks
    error('Row Number (%d) and nSector*nBlocks (%d) not equal', nRows, nSector*nBlocks);
end

%% preprocessing：Categories->Sector
classIdx = cell(nClass,1);
for k = 1:nClass
    classIdx{k} = find(M(:,k)==1);
    if isempty(classIdx{k})
        warning('No target sector for category %d', k);
    end
end

%% Full sample departmental benchmark share (used to handle situations where the total amount of a certain province's category is 0 but needs to be allocated)
total_sector_all = zeros(nSector,1);
for p = 1:nProv
    col = F(:,p);
    X = reshape(col, [nSector, nBlocks]);   % 39 x 31
    total_sector_all = total_sector_all + sum(X,2);
end
total_sector_all_sum = sum(total_sector_all);
if total_sector_all_sum == 0
    error('total 0');
end

%% Initialize output
F_new = zeros(size(F));

%% Adjust by province cycle
for p = 1:nProv
    col = F(:,p);
    X = reshape(col, [nSector, nBlocks]);   % 39 x 31
    
    current_class = zeros(nClass,1);
    for k = 1:nClass
        idx = classIdx{k};
        if isempty(idx)
            current_class(k) = 0;
        else
            current_class(k) = sum(sum(X(idx,:)));
        end
    end
    
    total = sum(current_class);
    if total == 0
        warning('Province %d total is 0', p);
        classShare_global = zeros(nClass,1);
        for k = 1:nClass
            idx = classIdx{k};
            classShare_global(k) = sum(total_sector_all(idx));
        end
        if sum(classShare_global) == 0
            error('total categories is 0');
        end
        classShare_global = classShare_global / sum(classShare_global);
        target_class = S(:,p) * (total);  % total is zero -> still zero
        % But if user expects nonzero totals, leave zeros.
        % Keep X_new as zeros:
        X_new = X;
        F_new(:,p) = reshape(X_new, [nRows,1]);
        continue;
    end
    
    target_class = S(:,p) * total;   % 8 x 1
    
    scale = zeros(nClass,1);
    zero_idx = (current_class == 0);
    nonzero_idx = ~zero_idx;
    
    % For current_class > 0: scale = target/current
    scale(nonzero_idx) = target_class(nonzero_idx) ./ current_class(nonzero_idx);
    
    % For current_class == 0:
    for k = find(zero_idx)'
        if target_class(k) == 0
            scale(k) = 1;
        else
            scale(k) = NaN;
        end
    end
    
    scale_sector = ones(nSector,1);
    for k = 1:nClass
        idx = classIdx{k};
        if isempty(idx)
            continue;
        end
        if ~isnan(scale(k))
            scale_sector(idx) = scale(k);
        else
            scale_sector(idx) = NaN;
        end
    end
    
    valid_idx = ~isnan(scale_sector);
    X_new = X;
    X_new(valid_idx, :) = X(valid_idx, :) .* scale_sector(valid_idx);
    
    classes_need = find(any(isnan(scale_sector)));
    for k = classes_need'
        idx = classIdx{k};
        denom = sum(total_sector_all(idx));
        if denom == 0
            warning('Category %d is also 0; province %d uniform distribution of target values to %d sectors', k, p, numel(idx));
            dept_share = ones(numel(idx),1) / numel(idx);
        else
            dept_share = total_sector_all(idx) / denom;
        end
        
        tgt = target_class(k);
        dept_target_totals = tgt * dept_share;
        
        for di = 1:numel(idx)
            s = idx(di);
            orig_vec = X(s,:); 
            orig_sum = sum(orig_vec);
            if orig_sum == 0
                if nBlocks > 0
                    source_shares = ones(1,nBlocks) / nBlocks;
                else
                    source_shares = zeros(1,nBlocks);
                end
            else
                source_shares = orig_vec / orig_sum;
            end
            X_new(s,:) = dept_target_totals(di) * source_shares;
        end
    end
    
    % Avoid small numerical errors that may lead to overall non conservation
    orig_total = sum(X(:));
    new_total = sum(X_new(:));
    if new_total ~= 0
        correction = orig_total / new_total;
        X_new = X_new * correction;
    end
    F_new(:,p) = reshape(X_new, [nRows,1]);
end