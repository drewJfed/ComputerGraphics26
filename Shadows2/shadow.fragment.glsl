varying vec2 our_uv;
varying vec3 our_norm;
varying vec3 our_pos;
varying vec3 init_pos;
uniform float time;
uniform vec3 lights[3];
uniform vec3 lightColors[3];
uniform vec3 spheres[50];
uniform float lightCount;
uniform float sphereCount;

/*
  O: line origin (tuple/vector x, y, z)
  L: The other point on the line
  C: sphere center (tuple/vector x, y, z)
  D: line direction (tuple/vector x, y, z) - should be normalized
  r: sphere radius
*/
float calcShade(vec3 O,vec3 P, vec3 C,float r){
  vec3 D=(P-O); // N-dim "slope" of line from O to P
  vec3 L=(O-C); // Line from our point to the center of the sphere

  vec3 ND=D/length(D);
  float a = dot(ND,ND);
  float b = 2.0 * dot(ND,L);
  float c = (dot(L,L)) - (r * r);

  float disc = b * b - 4.0 * a * c;
  if (disc<=0.0) return 1.0; // No solutions return no shading

  float sqrt_disc = sqrt(disc);
  float t1 = (-b - sqrt_disc) / (2.0 * a);
  float t2 = (-b + sqrt_disc) / (2.0 * a);
  if ((t1>=0.0 ) || (t2>=0.0 )) return 0.0;
  else return 1.0;
}

void main() {
    vec3 colorTotal;
    int i;
    for (i=0;i<int(lightCount);i++) {
      vec3 dir=lights[i]-our_pos;
      float ldir=length(dir);
      if (ldir>0.0) {
        float cosangle=dot(our_norm,dir/ldir);// /ldir;
        float dfact=100.0/(ldir*ldir);
        int s;
        int nearest=0;
        float nearestD=length(our_pos-spheres[0]);
        for (s=1;s<int(sphereCount);s++){  // Find ourselves in the sphere array
          float testD=length(our_pos-spheres[s]);
          if (nearestD>testD) {
            nearest=s;
            nearestD=testD;
          }
        }
        float impacted=1.0;
        for (s=0;s<int(sphereCount);s++){
//            notShaded*=1.0-abs(sign(s-nearest));
            if (s!=nearest) // the sphere is not ourselves
              impacted*=calcShade(our_pos,lights[i],spheres[s],0.5);
//              if (calcShade(our_pos,lights[i],spheres[s],0.5)==0.0){
//                notShaded=0.0;
//              }
        }
        if (impacted>0.0){
          // Mirror bounce off the surface
        }
        colorTotal+=impacted*lightColors[i]*cosangle*dfact; //+
      }
    }
    gl_FragColor=vec4(colorTotal+vec3(0.25,0.25,0.25),1.0);
}