%% 
clear all;
clc;

A = 10:1:120;
tab = [A', zeros(length(A),1)];

for i = 1:length(A)
    Arad = A(i)*pi/180;
    tab(i,2) = A_to_force(Arad); 
end

save('inverse_tab','tab');