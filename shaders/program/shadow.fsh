varying vec2 texcoord;
varying vec4 glcolor;

uniform sampler2D texture;

void main() {
    vec4 color = texture2D(texture, texcoord);
    if (color.a < 0.1) discard;
    gl_FragData[0] = color * glcolor;
}
