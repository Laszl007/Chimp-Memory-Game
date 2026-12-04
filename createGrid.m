function buttons = createGrid(fig, clickFcn)
% makes the 5 by 8 grid of squares, laid out like a spreadsheet
% (column letters A-H on top, row numbers 1-5 on the side)
%   fig      - the window to put the grid in
%   clickFcn - function that runs when a square is clicked
%   buttons  - 5 by 8 array with the button for each square

rows = 5;
cols = 8;
w = 0.105;      % width of one square
h = 0.13;       % height of one square
x0 = 0.08;      % left edge of the grid (leaves room for the row numbers)
y0 = 0.76;      % top edge of the grid (under the column letters)
letters = 'ABCDEFGH';

% column letters across the top
for c = 1:cols
    uicontrol(fig,'Style','text','String',letters(c),'Units','normalized', ...
        'Position',[x0+(c-1)*w y0 w 0.05],'BackgroundColor',[0.85 0.85 0.85], ...
        'ForegroundColor','k','FontSize',11,'FontWeight','bold');
end

for r = 1:rows
    y = y0 - r*h;

    % row number down the left side
    uicontrol(fig,'Style','text','String',num2str(r),'Units','normalized', ...
        'Position',[0.02 y 0.06 h],'BackgroundColor',[0.85 0.85 0.85], ...
        'ForegroundColor','k','FontSize',11,'FontWeight','bold');

    % the squares in this row; each one passes its row and column to clickFcn
    for c = 1:cols
        buttons(r,c) = uicontrol(fig,'Style','pushbutton','String','', ...
            'Units','normalized','Position',[x0+(c-1)*w y w h], ...
            'BackgroundColor','w','ForegroundColor','k', ...
            'FontSize',20,'FontWeight','bold', ...
            'Callback',{clickFcn,r,c});
    end
end

end
