%% ============================================================
%  CATL Project: Transient Thermal Modeling of an 800 V Battery Module
%  Author: Saurabh Patankar
%  Output: Academic PDF Report with Figures & MATLAB Code (Toolbox-Free)
% =============================================================
clc; clear; close all;

import mlreportgen.dom.*;
import mlreportgen.report.*;

% === Initialize Report ===
r = Report('Saurabh_Patankar_CATL_Thermal_Modeling_Report','pdf');

% --- A4 Portrait Layout ---
ps = PageSize;
ps.Width  = '21cm';
ps.Height = '29.7cm';
r.Layout.PageSize = ps;

%% === Title Page ===
tp = TitlePage;
tp.Title = 'Transient Thermal Modeling of an 800 V Battery Module in MATLAB';
tp.Author = 'Saurabh Patankar';
tp.Publisher = 'Technical Project Report';
add(r,tp);
add(r, TableOfContents);

%% === Abstract ===
ch1 = Chapter('Title','Abstract');
txt = ['This project analyzes transient temperature behavior in an 800 V electric vehicle ' ...
       'battery module using MATLAB. The study, inspired by CATL''s high-density battery ' ...
       'systems, investigates the impact of coolant velocity on cell temperature rise, ' ...
       'heat rejection, and system-level thermal stability.'];
add(ch1, Paragraph(txt));
add(r,ch1);

%% === Methodology & Governing Equations ===
ch2 = Chapter('Title','Methodology & Governing Equations');
p1 = Paragraph('The energy balance for each battery cell is given by:');
add(ch2,p1);

eq1 = Paragraph('$$m_{cell} c_p \\frac{dT}{dt} = \\dot{Q}_{gen} - \\dot{Q}_{cool}$$');
eq1.Style = {FontSize('12pt')};
add(ch2,eq1);

p2 = Paragraph('The cooling power due to forced convection through the coolant channels is:');
add(ch2,p2);

eq2 = Paragraph('$$\\dot{Q}_{cool} = \\dot{m} c_p (T_{out} - T_{in})$$');
eq2.Style = {FontSize('12pt')};
add(ch2,eq2);

p3 = Paragraph(['These equations were solved iteratively for transient temperature evolution, ' ...
                'considering varying coolant flow rates to evaluate their effect on maximum cell temperature.']);
add(ch2,p3);
add(r,ch2);

%% === Simulation Results ===
ch3 = Chapter('Title','Simulation Results');
p4 = Paragraph('The following figures show transient thermal responses and heat rejection trends for different coolant flow velocities.');
add(ch3,p4);

imgFiles = {'result 1.jpg','result 2.jpg','result 3.jpg','result 4.jpg'};
for i = 1:length(imgFiles)
    if isfile(imgFiles{i})
        im = Image(imgFiles{i});
        im.Width = '13cm'; im.Height = '8cm';
        add(ch3,im);
        add(ch3,Paragraph(['Figure ',num2str(i),'. CATL Simulation Output ',num2str(i)]));
    else
        add(ch3,Paragraph([' Missing figure: ',imgFiles{i}]));
    end
end
add(r,ch3);

%% === MATLAB Code Appendix (Toolbox-Free Color Highlighting) ===
ch4 = Chapter('Title','Appendix: MATLAB Code');
add(ch4, Paragraph('Full MATLAB script used for this simulation:'));

codeFile = 'CATL_Thermal_Model_Advanced.m';
if isfile(codeFile)
    codeText = fileread(codeFile);
    codeLines = splitlines(codeText);

    for i = 1:length(codeLines)
        ln = strtrim(codeLines{i});
        % Simple color logic
        if startsWith(ln,'%')
            color = 'green';        % Comments
        elseif contains(ln,'for') || contains(ln,'if') || contains(ln,'end') ...
                || contains(ln,'function') || contains(ln,'=') || contains(ln,'while')
            color = 'blue';         % Keywords
        else
            color = 'black';        % Regular code
        end
        t = Text([ln newline]);
        t.Style = {FontFamily('Courier New'), Color(color)};
        add(ch4, Paragraph(t));
    end
else
    add(ch4, Paragraph(' MATLAB code file not found: CATL_Thermal_Model_Advanced.m'));
end
add(r,ch4);

%% === Close Report ===
close(r);
rptview(r.OutputPath);
disp(' CATL report generated successfully.');
