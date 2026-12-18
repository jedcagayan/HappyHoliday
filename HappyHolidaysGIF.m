%% Happy Holidays from MATLAB - the MATLAB logo as the tree (animated GIF)
% The MATLAB logo (L-shaped membrane) coloured with a green gradient stands on
% a slim trunk. It is decorated with lights, baubles, gifts and a 3-D star,
% with a snowy scene around it. Run the script to write HappyHolidays.gif in
% the current folder.

clear; clc; close all
rng(2026)

nFrames = 60;           % 30, 60 or 90 so the light twinkle loops cleanly
delay   = 0.075;        % seconds per frame
gifName = 'HappyHolidays.gif';

%% Figure and axes
bg  = [0.02 0.05 0.14];
fig = figure('Color',bg,'Position',[100 60 640 760],'Name','Happy Holidays', ...
    'MenuBar','none','ToolBar','none','Resize','off');
ax  = axes(fig,'Position',[0 0 1 0.9]);
hold(ax,'on'); axis(ax,'off','vis3d');
ax.DataAspectRatio = [1 1 1];
ax.XLim = [-30 70]; ax.YLim = [-30 70]; ax.ZLim = [-24 78];

palette = [1.00 0.82 0.30     % gold
           0.55 0.85 1.00     % ice blue
           0.95 0.95 1.00     % silver
           0.80 0.55 1.00     % violet
           1.00 0.55 0.50];   % coral

%% The logo: taller and thinner than the stock L-shaped membrane
sx = 0.75;                      % thinner footprint
sz = 1.4;                       % taller peaks
L  = 40*membrane(1,25);
n  = size(L,1);
[QX,QY] = meshgrid(linspace(1,n,3*n-2));                 % finer grid for a smooth surface
Zo = interp2(1:n,1:n,L*sz,QX,QY,'cubic');                % smooth logo surface
xf = QX(1,:)*sx;   yf = xf;
x0 = mean(xf);                                           % centre of the logo
Zs = Zo;
zMin = min(Zs(:));

% Colour: dark-to-light green with height, snow on the flat part
tt    = max(Zo,0)/max(Zo(:));
dark  = [0.02 0.24 0.15];   lite = [0.20 0.68 0.36];
shade = ones(size(Zo));
shade(Zo <= 0) = 0.8;
w     = (Zo > -0.3).*(1 - min(max((Zo-0.2)/2.3,0),1));
Ctree = zeros([size(Zo) 3]);
for q = 1:3
    col = (dark(q) + (lite(q)-dark(q))*tt.^0.9).*shade;
    Ctree(:,:,q) = col + (1-col).*w;
end
s = surface(ax,xf,yf,Zs,Ctree,'EdgeColor','none','FaceColor','interp');
s.FaceLighting = 'gouraud';
s.AmbientStrength = 0.45;
s.DiffuseStrength = 0.65;
s.BackFaceLighting = 'lit';
s.SpecularStrength = 0.35;
s.SpecularExponent = 10;
light(ax,'Position',[x0+60 x0+120 90],'Style','local','Color',[0.45 0.8 0.8]);
light(ax,'Position',[0.5 -1 0.4],'Color',[0.7 0.7 0.5]);
light(ax,'Position',[x0-60 x0-60 110],'Style','local','Color',[0.7 0.7 0.7]);

%% Small tree trunk
zGnd = zMin - 0.3;
zT   = -0.4;                                             % just under the flat part
Rt = 3.5;  Rb = 4.5;
th = linspace(0,2*pi,121);
v  = linspace(0,1,24)';
Rp = (Rb + (Rt-Rb)*v + 1.5*exp(-12*v)).*(1 + 0.05*sin(11*th) + 0.025*sin(23*th+1));
bark = (0.55 + 0.45*(0.5+0.5*sin(11*th))).*(0.8 + 0.3*v);
base = [0.40 0.25 0.14];
Ct = zeros([size(Rp) 3]);
for q = 1:3, Ct(:,:,q) = base(q)*bark; end
surf(ax,x0+Rp.*cos(th),x0+Rp.*sin(th),zGnd + (zT-zGnd)*v + 0*th,Ct, ...
    'EdgeColor','none','FaceColor','interp','FaceLighting','gouraud', ...
    'AmbientStrength',0.55);

%% Snowy ground
Rg = 48;
gz = @(r) zGnd - 2*(r/Rg).^6;
[rr,tt2] = meshgrid(linspace(0,Rg,50),linspace(0,2*pi,100));
surf(ax,x0+rr.*cos(tt2),x0+rr.*sin(tt2),gz(rr),'EdgeColor','none', ...
    'FaceColor',[0.90 0.94 1.0],'AmbientStrength',0.8);

%% Garland of lights along the contour lines of the logo
levels = [-14 -7 7 14 21 28 35 42 49];
Cc = contourc(xf,yf,Zo,levels);
lx = []; ly = []; lz = [];
k = 1;
while k < size(Cc,2)
    m  = Cc(2,k);
    xs = Cc(1,k+1:k+m);
    ys = Cc(2,k+1:k+m);
    zs = interp2(xf,yf,Zs,xs,ys) + 0.9;
    plot3(ax,xs,ys,zs,'-','Color',[1.0 0.85 0.45],'LineWidth',0.8);
    pick = 1:22:m;
    lx = [lx, xs(pick)]; ly = [ly, ys(pick)]; lz = [lz, zs(pick)]; %#ok<AGROW>
    k = k + m + 1;
end
nl  = numel(lx);
idx = mod(0:nl-1,size(palette,1)) + 1;
hGlow  = scatter3(ax,lx,ly,lz,150,palette(idx,:),'filled','MarkerFaceAlpha',0.15);
hLight = scatter3(ax,lx,ly,lz, 26,palette(idx,:),'filled');

%% Baubles on the logo
nb = 28;
cand = find(Zo(:) > 3);
pick = cand(randperm(numel(cand),nb));
cb = palette(randi(size(palette,1),nb,1),:);
scatter3(ax,QX(pick)*sx,QY(pick)*sx,Zs(pick)+1.6,90,cb,'filled', ...
    'MarkerEdgeColor',[1 1 1],'MarkerEdgeAlpha',0.5);

%% Gifts on the flat (snowy) part of the logo
giftBox(ax,[ 7.0 27.0 0],[7.0 7.0 6.0],[0.18 0.42 0.85],[1.00 0.82 0.30]);
giftBox(ax,[14.5 25.0 0],[5.0 5.0 4.5],[0.55 0.30 0.80],[0.95 0.95 1.00]);
giftBox(ax,[14.0 32.5 0],[6.0 6.0 5.5],[0.95 0.95 1.00],[1.00 0.40 0.40]);
giftBox(ax,[ 5.0 33.5 0],[4.5 4.5 4.0],[0.10 0.70 0.70],[1.00 0.82 0.30]);

%% Star above the highest peak (a 3-D faceted star)
[~,kmax] = max(Zs(:));
[pr,pc]  = ind2sub(size(Zs),kmax);
cx = xf(pc); cy = yf(pr); cz = Zs(kmax) + 10;
drawStar3D(ax,[cx cy cz],6.5,2.7,3.2,[1.0 0.82 0.25]);
light(ax,'Position',[cx+25 cy-25 cz+20],'Style','local','Color',[1 0.95 0.8]);

%% Gifts at the foot of the trunk (on the side away from the low arch)
foot = [105 4.8 11;  150 5.5 11;  195 5.0 11;  240 4.6 11;  125 4.2 18;  215 4.6 18];
for k = 1:size(foot,1)
    a = deg2rad(foot(k,1));  r = foot(k,3);  b = foot(k,2);
    giftBox(ax,[x0+r*cos(a) x0+r*sin(a) gz(r)],[b b b*0.9], ...
        palette(mod(k+1,5)+1,:)*0.8,[1 1 1]);
end

%% Decorations around the tree
word = 'TECHSOURCE';                                 % 3-D letters, outer ring
Hl = 15;  Dl = 3.5;  rl = 41.5;                        % letter height, depth, ring radius
gap  = deg2rad(75);                                  % empty space between the last E and the first T
step = (2*pi - gap)/(numel(word)-1);                 % spacing between letters
th0  = -pi/3 - (numel(word)-1)/2*step;               % centres the word across the front at the start
for k = 1:numel(word)
    P  = glyphPoly(word(k));
    ang = th0 + (k-1)*step;
    drawLetter(ax,P,[x0+rl*cos(ang) x0+rl*sin(ang) gz(rl)-0.2],ang,Hl,Dl, ...
        palette(mod(k-1,5)+1,:));
end
kinds = repmat('SBGBBG',1,3);                        % inner ring: snowmen, baubles, gifts
slots = linspace(0,2*pi,19);  slots(end) = [];
r = 34;
for k = 1:numel(slots)
    xk = x0 + r*cos(slots(k));  yk = x0 + r*sin(slots(k));
    switch kinds(k)
        case 'S', drawSnowman(ax,xk,yk,gz(r),1.4);
        case 'B', drawSphere(ax,[xk yk gz(r)+2.4],2.4,palette(mod(k,5)+1,:));
        case 'G', giftBox(ax,[xk yk gz(r)],[6 6 5.5],palette(mod(k,5)+1,:)*0.8,[1 1 1]);
    end
end

%% Falling snow (each flake makes a whole number of laps so the loop is seamless)
ns  = 550;
zb  = zGnd;  H = 100;
sxlo = -30;  sw = 100;
xs0 = sxlo + sw*rand(ns,1);
ys0 = sxlo + sw*rand(ns,1);
zs0 = zb + H*rand(ns,1);
lap = randi(3,ns,1);
ph  = 2*pi*rand(ns,1);
hSnow = scatter3(ax,xs0,ys0,zs0,2+14*rand(ns,1).^3,[1 1 1],'filled', ...
    'MarkerFaceAlpha',0.85);

%% Text
annotation(fig,'textbox',[0 0.90 1 0.08],'String','Happy Holidays', ...
    'Color',[1 1 1],'FontSize',32,'FontWeight','bold','FontName','Georgia', ...
    'HorizontalAlignment','center','VerticalAlignment','middle','EdgeColor','none');
annotation(fig,'textbox',[0 0.865 1 0.04], ...
    'String','Wishing you a season of joy, curiosity and clean code', ...
    'Color',[1 0.85 0.45],'FontSize',12,'FontName','Georgia', ...
    'HorizontalAlignment','center','VerticalAlignment','middle','EdgeColor','none');
annotation(fig,'textbox',[0.03 0.01 0.5 0.04], ...
    'String',['Made with MATLAB ' version('-release')], ...
    'Color',[0.75 0.8 0.9],'FontSize',11,'EdgeColor','none', ...
    'VerticalAlignment','middle');

%% Animate: rotate the camera, twinkle the lights, let the snow fall
if isfile(gifName), delete(gifName); end
view(ax,[30 18]); drawnow
viewAngle = ax.CameraViewAngle*1.2;
for f = 0:nFrames-1
    p = f/nFrames;
    view(ax,[30 + 360*p, 18]);
    ax.CameraViewAngle = viewAngle;

    shift = floor(f/6);
    c = palette(mod(idx + shift - 1,size(palette,1)) + 1,:);
    hLight.CData = c;
    hGlow.CData  = c;

    hSnow.XData = xs0 + 2*sin(2*pi*lap.*p + ph);
    hSnow.YData = ys0 + 2*cos(2*pi*lap.*p + ph);
    hSnow.ZData = zb + mod(zs0 - zb - lap*H*p,H);

    drawnow
    fr_ = getframe(fig);
    [A,map] = rgb2ind(frame2im(fr_),256);
    if f == 0
        imwrite(A,map,gifName,'gif','LoopCount',Inf,'DelayTime',delay);
        imwrite(frame2im(fr_),'HappyHolidays_frame1.png');
    else
        imwrite(A,map,gifName,'gif','WriteMode','append','DelayTime',delay);
    end
end
fprintf('Saved %s (%d frames)\n',gifName,nFrames);

%% Helpers
function drawBox(ax,c,sz,col)
V = c + sz/2.*[-1 -1 -1; 1 -1 -1; 1 1 -1; -1 1 -1; -1 -1 1; 1 -1 1; 1 1 1; -1 1 1];
F = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
patch(ax,'Vertices',V,'Faces',F,'FaceColor',col,'EdgeColor','none', ...
    'FaceLighting','flat','AmbientStrength',0.5,'DiffuseStrength',0.8, ...
    'SpecularStrength',0.3);
end

function giftBox(ax,base,sz,col,rib)
c = base + [0 0 sz(3)/2];
drawBox(ax,c,sz,col);
drawBox(ax,c,[sz(1)*0.18 sz(2)*1.03 sz(3)*1.02],rib);
drawBox(ax,c,[sz(1)*1.03 sz(2)*0.18 sz(3)*1.02],rib);
top = base + [0 0 sz(3)];
drawSphere(ax,top + [ sz(1)*0.17 0 sz(1)*0.12],sz(1)*0.17,rib);
drawSphere(ax,top + [-sz(1)*0.17 0 sz(1)*0.12],sz(1)*0.17,rib);
end

function drawSphere(ax,c,r,col)
[xs,ys,zs] = sphere(18);
surf(ax,c(1)+r*xs,c(2)+r*ys,c(3)+r*zs,'EdgeColor','none','FaceColor',col, ...
    'FaceLighting','gouraud','AmbientStrength',0.45,'SpecularStrength',0.6);
end

function drawCone(ax,c,r,h,col)
[cx,cy,cz] = cylinder([r 0],28);
surf(ax,c(1)+cx,c(2)+cy,c(3)+cz*h,'EdgeColor','none','FaceColor',col, ...
    'FaceLighting','gouraud','AmbientStrength',0.45);
end

function P = glyphPoly(ch)
% Outline of a bold letter as a polyshape, height 1, centred, sitting on y = 0.
fig = figure('Visible','off','Color','w','Position',[0 0 300 300],'MenuBar','none');
a = axes(fig,'Position',[0 0 1 1]);  axis(a,'off');  a.XLim = [0 1];  a.YLim = [0 1];
text(a,0.5,0.5,ch,'FontName','Arial Black','FontSize',140, ...
    'HorizontalAlignment','center','VerticalAlignment','middle');
img = print(fig,'-RGBImage');
close(fig);
I  = flipud(mean(img,3) < 128);
r  = find(any(I,2));  c = find(any(I,1));
I  = padarray_(I(r(1):r(end),c(1):c(end)),3);
Is = conv2(double(I),ones(3)/9,'same');
Cc = contourc(Is,[0.5 0.5]);
xs = {};  ys = {};
k = 1;
while k < size(Cc,2)
    m = Cc(2,k);
    xs{end+1} = Cc(1,k+1:3:k+m)'; %#ok<AGROW>
    ys{end+1} = Cc(2,k+1:3:k+m)'; %#ok<AGROW>
    k = k + m + 1;
end
w = warning('off','all');
P = polyshape(xs,ys,'Simplify',true);
warning(w);
[xl,xr] = bounds(P.Vertices(:,1));
[yl,yr] = bounds(P.Vertices(:,2));
P = translate(P,-(xl+xr)/2,-yl);
P = scale(P,1/(yr-yl),[0 0]);
end

function B = padarray_(A,n)
B = false(size(A,1)+2*n,size(A,2)+2*n);
B(n+1:end-n,n+1:end-n) = A;
end

function drawLetter(ax,P,cen,ang,H,D,col)
% Extrude a letter outline into a solid block that faces outward from the centre.
tdir = [-sin(ang) cos(ang) 0];      % to the viewer's right
ndir = [ cos(ang) sin(ang) 0];      % outward
toW  = @(uv,dep) cen + uv(:,1)*H*tdir + dep*ndir + uv(:,2)*H*[0 0 1];
T  = triangulation(P);
pt = T.Points;  tri = T.ConnectivityList;  nv = size(pt,1);
patch(ax,'Vertices',[toW(pt,D/2); toW(pt,-D/2)],'Faces',[tri; tri+nv], ...
    'FaceColor',col,'EdgeColor','none','FaceLighting','flat', ...
    'BackFaceLighting','lit','AmbientStrength',0.55,'DiffuseStrength',0.8, ...
    'SpecularStrength',0.4);
V = zeros(0,3);  F = zeros(0,4);
for i = 1:numboundaries(P)
    [bx,by] = boundary(P,i);
    bx(end+1) = bx(1);  by(end+1) = by(1);          %#ok<AGROW>
    m = numel(bx) - 1;
    n0 = size(V,1);
    V = [V; toW([bx by],D/2); toW([bx by],-D/2)];   %#ok<AGROW>
    j = (1:m)';
    F = [F; n0+j, n0+j+1, n0+j+1+m+1, n0+j+m+1];    %#ok<AGROW>
end
patch(ax,'Vertices',V,'Faces',F,'FaceColor',col*0.85,'EdgeColor','none', ...
    'FaceLighting','flat','BackFaceLighting','lit','AmbientStrength',0.55, ...
    'DiffuseStrength',0.8,'SpecularStrength',0.4);
end

function drawSnowman(ax,x,y,z0,k)
white = [0.96 0.97 1.0];  dark = [0.05 0.05 0.05];
drawSphere(ax,[x y z0+3.2*k],3.2*k,white);
drawSphere(ax,[x y z0+8.2*k],2.4*k,white);
hz = z0 + 11.8*k;
drawSphere(ax,[x y hz],1.7*k,white);
[cx,cy,cz] = cylinder([0.35 0]*k,10);                     % carrot nose
surf(ax,x+1.4*k+cz*2.0*k,y+cx,hz-0.2*k+cy,'EdgeColor','none','FaceColor',[1.0 0.5 0.1]);
drawSphere(ax,[x+1.55*k y+0.55*k hz+0.5*k],0.22*k,dark);
drawSphere(ax,[x+1.55*k y-0.55*k hz+0.5*k],0.22*k,dark);
drawSphere(ax,[x+2.2*k y z0+8.8*k],0.3*k,dark);
drawSphere(ax,[x+2.2*k y z0+7.6*k],0.3*k,dark);
[cx,cy,cz] = cylinder(1.2*k,24);                          % hat
surf(ax,x+cx,y+cy,hz+1.2*k+cz*2.0*k,'EdgeColor','none','FaceColor',[0.08 0.08 0.1]);
[cx,cy,cz] = cylinder(1.9*k,24);
surf(ax,x+cx,y+cy,hz+1.2*k+cz*0.25*k,'EdgeColor','none','FaceColor',[0.08 0.08 0.1]);
end

function drawStar3D(ax,c,Ro,Ri,d,col)
a   = linspace(0,2*pi,11) + pi/2;  a(end) = [];
rad = repmat([Ro Ri],1,5);
V = [c(1)+rad.*cos(a); c(2)*ones(1,10); c(3)+rad.*sin(a)]';
V = [V; c(1) c(2)+d c(3); c(1) c(2)-d c(3)];
F = zeros(20,3);
for i = 1:10
    j = mod(i,10) + 1;
    F(i,:)    = [i j 11];
    F(10+i,:) = [j i 12];
end
patch(ax,'Vertices',V,'Faces',F,'FaceColor',col,'EdgeColor','none', ...
    'FaceLighting','flat','BackFaceLighting','lit','AmbientStrength',0.55, ...
    'DiffuseStrength',0.8,'SpecularStrength',0.9,'SpecularExponent',15);
end
