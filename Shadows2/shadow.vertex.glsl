varying vec2 our_uv;
varying vec3 our_norm;
varying vec3 our_pos;
uniform vec3 lights[3];
uniform float lightCount;
uniform float time;
void main(){
    our_uv=uv;
    our_norm=normal;
    our_pos=(modelMatrix * vec4(position,1.0)).xyz;
    gl_Position = projectionMatrix * modelViewMatrix*vec4(position,1.0);
}