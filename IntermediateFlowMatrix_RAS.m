%% This code caculated intermediate flow matrix based on the A matrix in the benchmark table and the processed data,the weighting step is completed in Excel.
%% Taking the solution of the intermediate flow matrix for 2000 as an example (based on the 2002 benchmark table), matrix solutions for other years only require replacing the corresponding variables in this code.
filename = 'Processed total output, value added, and intermediate input data.xlsx';
OtVadata = importdata(filename);
filename1 = 'Benchmark table 2002.xlsx';
sheet = 'MRIO2002';
IO2002data = importdata(filename1,sheet);

interuse2000 = IO2002data.data(1:1209,1171).*(1667710755/sum(IO2002data.data(1:1209,1171)));%intermediate use,'1667710755' is the total intermediate use value in benchmark table 2002.
interinput2000 = reshape(OtVadata.data.IntermediateInput(1:39,33:62),1,1170);%intermediate input
Ot2000 = reshape(OtVadata.data.TotalOutput(1:39,33:62),1,1170);% total output
A2002 = IO2002data.data(1:1209,1:1170)*inv(diag(IO2002data.data(end,1:1170)));
A2002(isnan(A2002)) = 0;
[m,n]=size(A2002);
for i=1:m%A矩阵中的负值改为0
    for j=1:n
        if A2002(i,j)<0
            A2002(i,j)=0;
        end
    end
end

%% Using RAS method to solve the intermediate flow matrix
[m,n]=size(A2002);
U1=[];
R1=[];
CsIx=A2002.*(Ot2000);
for i=1:m
    U1(i)=sum(CsIx(i,:));
    R1(i)=interuse2000(i)/U1(i);
end
R1(isnan(R1)) = 0;
R1(isinf(R1)) = 0;
Z_R1=diag(R1)*CsIx;
for j=1:n
    V1(j)=sum(Z_R1(:,j));
    S1(j)=interinput2000(j)/V1(j);
end
S1(isnan(S1)) = 0;
S1(isinf(S1)) = 0;
Z_S1=Z_R1*diag(S1);

%% Set the number of iterations and calculate the error value after each iteration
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
        Rx(i)=interuse2000(i)/Ux(i);
        if isnan(Rx(i)) || isinf(Rx(i))
            Rx(i) = 0;
        end
        Uro(i)=(Rx(i)-1)^2;
    end
    Zrx=diag(Rx)*Z_Sx;
    for j=1:n
        Vx(j)=sum(Zrx(:,j));
        Sx(j)=interinput2000(j)/Vx(j);
        if isnan(Sx(j)) || isinf(Sx(j))
            Sx(j) = 0;
        end
        Cro(j)=(Sx(j)-1)^2;
    end
    Erro(count)=sum(Uro)+sum(Cro);
    Z_Sx=Zrx*diag(Sx);
    count=count+1;
end
[ExPv,Exp]=min(Erro);
Z_Sx=Z_S1;
t=1;
while t<=Exp
    for i=1:m
        Ux(i)=sum(Z_Sx(i,:));
        Rx(i)=interuse2000(i)/Ux(i);
        if isnan(Rx(i)) || isinf(Rx(i))
            Rx(i) = 0;
        end
    end
    Zrx=diag(Rx)*Z_Sx;
    for j=1:n
        Vx(j)=sum(Zrx(:,j));
        Sx(j)=interinput2000(j)/Vx(j);
        if isnan(Sx(j)) || isinf(Sx(j))
            Sx(j) = 0;
        end
    end
    Z_Sx=Zrx*diag(Sx);% Sovled intermediate flow matrix
    t=t+1;
end
