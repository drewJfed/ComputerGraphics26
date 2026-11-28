varying vec2 our_uv;
varying vec3 our_norm;
uniform float time;
uniform vec3 defaultColor;
uniform vec3 lightLoc1,lightLoc2;
uniform vec3 LightColor1,LightColor2;
uniform float transparency;
uniform float reflectiv;

varying vec3 our_pos;

void main() {

    // --- LIGHT 1 ----- 
    vec3 norm = normalize(our_norm); // makes a vector of length 1

    vec3 dir = normalize(lightLoc1 - our_pos);
    vec3 direction = lightLoc1 - our_pos;

    float diff = max(dot(norm, dir), 0.0);
    vec3 diffuse = diff * LightColor1 / (reflectiv * length(direction)); // divisor adds proximity based intensity

    vec3 color= diffuse * defaultColor;

    float angle = dot(our_norm, direction) / length(direction);
    // --------------------

    // --- LIGHT 2 -----
    vec3 dir2 = normalize(lightLoc2 - our_pos);
    vec3 direction2 = lightLoc2 - our_pos;

    float diff2 = max(dot(norm, dir2), 0.0);
    vec3 diffuse2 = diff2 * LightColor2 / (reflectiv * length(direction2));

    vec3 color2 = diffuse2 * defaultColor;

    float angle2 = dot(our_norm, direction2) / length(direction2);
    // --------------------


    vec3 ambient = 0.05 * defaultColor;

    gl_FragColor=vec4(ambient + color * angle + color2 * angle2, transparency); 
    // transparency set as uniform from 0.0-1.0
    
}

