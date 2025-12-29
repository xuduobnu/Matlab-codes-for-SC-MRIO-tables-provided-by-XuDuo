%% This code is based on the final use structure data of the benchmark table and the final use row and column control variables of the target year. The RAS method is used to solve the final use matrix of the target year, and the weighting step is completed in Excel.
%% Example:Based on the structure of the 1997 benchmark table, the data for the year 2000 can be solved.
%% To solve the residential consumption matrix for other years, simply replace the corresponding variables in this code.
load('Finalrowcol.mat');
[m,n]=size(D1997);
% Possible negative values become 0
% D is the proportion matrix of each column in the final use matrix of the benchmark table to the sum of that column
for i=1:m
    for j=1:n
        if D1997(i,j)<0
            D1997(i,j)=0;
        end
    end
end

% Example:Based on the structure of the 1997 benchmark table, the data for the year 2000 can be solved.
U1=[];
R1=[];
CsIx=D1997.*(Finalcol2000_97);
for i=1:m
    U1(i)=sum(CsIx(i,:));
    R1(i)=Finaluse2000_97(i)/U1(i);% Row adjustment coefficient
end
R1(isnan(R1)) = 0;
R1(isinf(R1)) = 0;
Z_R1=diag(R1)*CsIx;
for j=1:n
    V1(j)=sum(Z_R1(:,j));
    S1(j)=Finalcol2000_97(j)/V1(j);% Column adjustment coefficient
end
S1(isnan(S1)) = 0;
S1(isinf(S1)) = 0;
Z_S1=Z_R1*diag(S1);% The final use matrix after row column conversion for the first calculation


%% Set the number of iterations and calculate the error after each iteration
count=1;
countin=1;
Erro=[];
Uro=[];
Cro=[];
Ux=[];
Rx=[];
Vx=[];
Sx=[];
Z_Sx=Z_S1;
while count<50
    for i=1:m
        Ux(i)=sum(Z_Sx(i,:));
        Rx(i)=Finaluse2000_97(i)/Ux(i);
        if isnan(Rx(i)) || isinf(Rx(i))
            Rx(i) = 0;
        end
        Uro(i)=(Rx(i)-1)^2;% Row erro value
    end
    Zrx=diag(Rx)*Z_Sx;
    for j=1:n
        Vx(j)=sum(Zrx(:,j));
        Sx(j)=Finalcol2000_97(j)/Vx(j);
        if isnan(Sx(j)) || isinf(Sx(j))
            Sx(j) = 0;
        end
        Cro(j)=(Sx(j)-1)^2;% Column erro value
    end
    Erro(count)=sum(Uro)+sum(Cro);
    Z_Sx=Zrx*diag(Sx);
    count=count+1;
end
[ExPv,Exp]=min(Erro);% Minimum error value and its location
Z_Sx=Z_S1;
t=1;
while t<=Exp
    for i=1:m
        Ux(i)=sum(Z_Sx(i,:));
        Rx(i)=Finaluse2000_97(i)/Ux(i);
        if isnan(Rx(i)) || isinf(Rx(i))
            Rx(i) = 0;
        end
    end
    Zrx=diag(Rx)*Z_Sx;
    for j=1:n
        Vx(j)=sum(Zrx(:,j));
        Sx(j)=Finalcol2000_97(j)/Vx(j);
        if isnan(Sx(j)) || isinf(Sx(j))
            Sx(j) = 0;
        end
    end
    Z_Sx=Zrx*diag(Sx); % The final use matrix obtained from the final solution
    t=t+1;
end
