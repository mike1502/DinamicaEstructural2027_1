%
%
%   Function to compute the distance between two point usin gVincenty
%   Inverse solution for an ellipse
%
%   s=distVincenty(lat1, lon1, lat2, lon2) 
%
%   Author: Leonardo Ramirez-Guzman
%   Modified version from Chris Veness 2002-2009
%
% 
function s=distVincenty(lat1, lon1, lat2, lon2) 
  
  lat1=pi*lat1/180;
  lon1=pi*lon1/180;
  
  lat2=pi*lat2/180;
  lon2=pi*lon2/180;
  
  a = 6378137;
  b = 6356752.3142;
  f = 1/298.257223563;  % WGS-84 ellipsiod
  L = (lon2-lon1);
  U1 = atan((1-f) * tan(lat1));
  U2 = atan((1-f) * tan(lat2));
  sinU1 = sin(U1);
  cosU1 = cos(U1);
  sinU2 = sin(U2);
  cosU2 = cos(U2);
  
  lambda = L;
  lambdaP=1;
  iterLimit = 100;
  while ((abs(lambda-lambdaP) > 1e-10 ) && (iterLimit>0))
     sinLambda = sin(lambda);
     cosLambda = cos(lambda);
     csl=cosU2*sinLambda;
     cssccl=(cosU1*sinU2-sinU1*cosU2*cosLambda);
     %sinSigma = sqrt((cosU2*sinLambda)   * (cosU2*sinLambda) + ...
     %(cosU1*sinU2-sinU1*cosU2*cosLambda) *  ...
     %(cosU1*sinU2-sinU1*cosU2*cosLambda));
     sinSigma = sqrt(csl*csl+cssccl*cssccl);
     %sinSigma = norm([cosU2*sinLambda,cosU1*sinU2-sinU1*cosU2*cosLambda]);
     
      if (sinSigma==0) 
          return  % co-incident points
      end
      
        cosSigma = sinU1*sinU2 + cosU1*cosU2*cosLambda;
        sigma = atan2(sinSigma, cosSigma);
        sinAlpha = cosU1 * cosU2 * sinLambda / sinSigma;
        cosSqAlpha = 1 - sinAlpha*sinAlpha;
        cos2SigmaM = cosSigma - 2*sinU1*sinU2/cosSqAlpha;
        if (isnan(cos2SigmaM)) 
            cos2SigmaM = 0;  % equatorial line: cosSqAlpha=0 (§6)
        end
     C = f/16*cosSqAlpha*(4+f*(4-3*cosSqAlpha));
        lambdaP = lambda;
        lambda = L + (1-C) * f * sinAlpha * ...
            (sigma + C*sinSigma*(cos2SigmaM+C*cosSigma*(-1+2*cos2SigmaM*cos2SigmaM)));
     
  end

  if (iterLimit==0) 
      return  % formula failed to converge
  end

  uSq = cosSqAlpha * (a*a - b*b) / (b*b);
  A = 1 + uSq/16384*(4096+uSq*(-768+uSq*(320-175*uSq)));
  B = uSq/1024 * (256+uSq*(-128+uSq*(74-47*uSq)));
  deltaSigma = B*sinSigma*(cos2SigmaM+B/4*(cosSigma*(-1+2*cos2SigmaM*cos2SigmaM)-...
    B/6*cos2SigmaM*(-3+4*sinSigma*sinSigma)*(-3+4*cos2SigmaM*cos2SigmaM)));
  s = b*A*(sigma-deltaSigma);
  
%  s = s.toFixed(3); % round to 1mm precision
%  return ;
%end