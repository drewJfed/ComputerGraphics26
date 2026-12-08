varying vec2 our_uv;
varying vec3 our_norm;
uniform float time;
uniform vec3 defaultColor;
uniform vec3 lightLoc1,lightLoc2;
uniform vec3 LightColor1,LightColor2;
uniform float transparency;
uniform float reflectiv;

uniform sampler2D map; // for road texture
uniform float useTexture; // ^

varying vec3 our_pos;

float xVal = 1.9;
float zVal = 3.5;

float Shadow(){
    
    if(our_pos.y < 0.1){  // only want shadows on the road
        // plane coords
        float x1 = xVal, y1 = 1.0, z1 = zVal;
        float x2 = xVal, y2 = 1.0, z2 = -zVal;
        float x3 = -xVal, y3 = 1.0, z3 = zVal;
        //float x6 = -xVal, y6 = 1.0, z6 = -zVal;

        // line coords
        float x4 = our_pos.x, y4 = our_pos.y, z4 = our_pos.z;
        float x5 = lightLoc1.x, y5 = lightLoc1.y, z5 = lightLoc1.z;
        
        float t1 = determinant(mat4(
            vec4(1.0, x1, y1, z1),
            vec4(1.0, x2, y2, z2),
            vec4(1.0, x3, y3, z3),
            vec4(1.0, x4, y4, z4)
        ));

        float t2 = determinant(mat4(
            vec4(1.0, x1, y1, z1),
            vec4(1.0, x2, y2, z2),
            vec4(1.0, x3, y3, z3),
            vec4(0.0, x5-x4, y5-y4, z5-z4)
        ));


        if(abs(t2) < 1e-6){  // parallel line
            return 1.0;
        } 
        float t = - t1 / t2;  // Light 1
        if (t < 1.0 && t > 0.0) {
        
            float x = x4 + (x5 - x4) * t;
            float y = y4 + (y5 - y4) * t;
            float z = z4 + (z5 - z4) * t;

            if (x > x3 && x < x1 && z > z2 && z < z1) {
                return 0.0;
            }
        }
    }

    return 1.0;
}

float Shadow2(){
    
    if (our_pos.y < 0.1){
        // plane coords
        float x1 = xVal, y1 = 1.0, z1 = zVal;
        float x2 = xVal, y2 = 1.0, z2 = -zVal;
        float x3 = -xVal, y3 = 1.0, z3 = zVal;
        //float x6 = -xVal, y6 = 1.0, z6 = -zVal;

        // line coords
        float x4 = our_pos.x, y4 = our_pos.y, z4 = our_pos.z;
        float x5 = lightLoc2.x, y5 = lightLoc2.y, z5 = lightLoc2.z;

        float t1 = determinant(mat4(
            vec4(1.0, x1, y1, z1),
            vec4(1.0, x2, y2, z2),
            vec4(1.0, x3, y3, z3),
            vec4(1.0, x4, y4, z4)
        ));

        float t2 = determinant(mat4(
            vec4(1.0, x1, y1, z1),
            vec4(1.0, x2, y2, z2),
            vec4(1.0, x3, y3, z3),
            vec4(0.0, x5-x4, y5-y4, z5-z4)
        ));

        if(abs(t2) < 1e-6){  // parallel line
            return 1.0;
        } 

        float t = - t1 / t2;  // Light 1

        if (t < 1.0 && t > 0.0) {
        
            float x = x4 + (x5 - x4) * t;
            float y = y4 + (y5 - y4) * t;
            float z = z4 + (z5 - z4) * t;

            if (x > x3 && x < x1 && z > z2 && z < z1) {
                return 0.0;
            }
        }
    }
    return 1.0;
}

void main() {
    vec3 baseColor = defaultColor;
    if (useTexture > 0.5) {  // allows for road texture
        baseColor = texture2D(map, our_uv).rgb;
    }

    // --- LIGHT 1 ----- 
    vec3 norm = normalize(our_norm); // makes a vector of length 1

    vec3 dir = normalize(lightLoc1 - our_pos);
    vec3 direction = lightLoc1 - our_pos;

    float diff = max(dot(norm, dir), 0.0);
    vec3 diffuse = diff * LightColor1 / (reflectiv * length(direction)); // divisor adds proximity based intensity

    vec3 color= diffuse * baseColor * Shadow();

    float angle = dot(our_norm, direction) / length(direction);
    // --------------------

    // --- LIGHT 2 -----
    vec3 dir2 = normalize(lightLoc2 - our_pos);
    vec3 direction2 = lightLoc2 - our_pos;

    float diff2 = max(dot(norm, dir2), 0.0);
    vec3 diffuse2 = diff2 * LightColor2 / (reflectiv * length(direction2));

    vec3 color2 = diffuse2 * baseColor * Shadow2();

    float angle2 = dot(our_norm, direction2) / length(direction2);
    // --------------------


    vec3 ambient = 0.25 * baseColor;

    gl_FragColor=vec4(ambient + color * angle + color2 * angle2, transparency); 
    // transparency set as uniform from 0.0-1.0
    
}

