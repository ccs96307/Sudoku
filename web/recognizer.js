(function dartProgram(){function copyProperties(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
b[r]=a[r]}}function mixinPropertiesHard(a,b){var t=Object.keys(a)
for(var s=0;s<t.length;s++){var r=t[s]
if(!b.hasOwnProperty(r)){b[r]=a[r]}}}function mixinPropertiesEasy(a,b){Object.assign(b,a)}var z=function(){var t=function(){}
t.prototype={p:{}}
var s=new t()
if(!(Object.getPrototypeOf(s)&&Object.getPrototypeOf(s).p===t.prototype.p))return false
try{if(typeof navigator!="undefined"&&typeof navigator.userAgent=="string"&&navigator.userAgent.indexOf("Chrome/")>=0)return true
if(typeof version=="function"&&version.length==0){var r=version()
if(/^\d+\.\d+\.\d+\.\d+$/.test(r))return true}}catch(q){}return false}()
function inherit(a,b){a.prototype.constructor=a
a.prototype["$i"+a.name]=a
if(b!=null){if(z){Object.setPrototypeOf(a.prototype,b.prototype)
return}var t=Object.create(b.prototype)
copyProperties(a.prototype,t)
a.prototype=t}}function inheritMany(a,b){for(var t=0;t<b.length;t++){inherit(b[t],a)}}function mixinEasy(a,b){mixinPropertiesEasy(b.prototype,a.prototype)
a.prototype.constructor=a}function mixinHard(a,b){mixinPropertiesHard(b.prototype,a.prototype)
a.prototype.constructor=a}function lazy(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){a[b]=d()}a[c]=function(){return this[b]}
return a[b]}}function lazyFinal(a,b,c,d){var t=a
a[b]=t
a[c]=function(){if(a[b]===t){var s=d()
if(a[b]!==t){A.fL(b)}a[b]=s}var r=a[b]
a[c]=function(){return r}
return r}}function makeConstList(a,b){if(b!=null)A.q(a,b)
a.$flags=7
return a}function convertToFastObject(a){function t(){}t.prototype=a
new t()
return a}function convertAllToFastObject(a){for(var t=0;t<a.length;++t){convertToFastObject(a[t])}}var y=0
function instanceTearOffGetter(a,b){var t=null
return a?function(c){if(t===null)t=A.cP(b)
return new t(c,this)}:function(){if(t===null)t=A.cP(b)
return new t(this,null)}}function staticTearOffGetter(a){var t=null
return function(){if(t===null)t=A.cP(a).prototype
return t}}var x=0
function tearOffParameters(a,b,c,d,e,f,g,h,i,j){if(typeof h=="number"){h+=x}return{co:a,iS:b,iI:c,rC:d,dV:e,cs:f,fs:g,fT:h,aI:i||0,nDA:j}}function installStaticTearOff(a,b,c,d,e,f,g,h){var t=tearOffParameters(a,true,false,c,d,e,f,g,h,false)
var s=staticTearOffGetter(t)
a[b]=s}function installInstanceTearOff(a,b,c,d,e,f,g,h,i,j){c=!!c
var t=tearOffParameters(a,false,c,d,e,f,g,h,i,!!j)
var s=instanceTearOffGetter(c,t)
a[b]=s}function setOrUpdateInterceptorsByTag(a){var t=v.interceptorsByTag
if(!t){v.interceptorsByTag=a
return}copyProperties(a,t)}function setOrUpdateLeafTags(a){var t=v.leafTags
if(!t){v.leafTags=a
return}copyProperties(a,t)}function updateTypes(a){var t=v.types
var s=t.length
t.push.apply(t,a)
return s}function updateHolder(a,b){copyProperties(b,a)
return a}var hunkHelpers=function(){var t=function(a,b,c,d,e){return function(f,g,h,i){return installInstanceTearOff(f,g,a,b,c,d,[h],i,e,false)}},s=function(a,b,c,d){return function(e,f,g,h){return installStaticTearOff(e,f,a,b,c,[g],h,d)}}
return{inherit:inherit,inheritMany:inheritMany,mixin:mixinEasy,mixinHard:mixinHard,installStaticTearOff:installStaticTearOff,installInstanceTearOff:installInstanceTearOff,_instance_0u:t(0,0,null,["$0"],0),_instance_1u:t(0,1,null,["$1"],0),_instance_2u:t(0,2,null,["$2"],0),_instance_0i:t(1,0,null,["$0"],0),_instance_1i:t(1,1,null,["$1"],0),_instance_2i:t(1,2,null,["$2"],0),_static_0:s(0,null,["$0"],0),_static_1:s(1,null,["$1"],0),_static_2:s(2,null,["$2"],0),makeConstList:makeConstList,lazy:lazy,lazyFinal:lazyFinal,updateHolder:updateHolder,convertToFastObject:convertToFastObject,updateTypes:updateTypes,setOrUpdateInterceptorsByTag:setOrUpdateInterceptorsByTag,setOrUpdateLeafTags:setOrUpdateLeafTags}}()
function initializeDeferredHunk(a){x=v.types.length
a(hunkHelpers,v,w,$)}var J={
cX(a,b,c,d){return{i:a,p:b,e:c,x:d}},
cl(a){var t,s,r,q,p,o=a[v.dispatchPropertyName]
if(o==null)if($.cU==null){A.fz()
o=a[v.dispatchPropertyName]}if(o!=null){t=o.p
if(!1===t)return o.i
if(!0===t)return a
s=Object.getPrototypeOf(a)
if(t===s)return o.i
if(o.e===s)throw A.d(A.dk("Return interceptor for "+A.l(t(a,o))))}r=a.constructor
if(r==null)q=null
else{p=$.ca
if(p==null)p=$.ca=v.getIsolateTag("_$dart_js")
q=r[p]}if(q!=null)return q
q=A.fE(a)
if(q!=null)return q
if(typeof a=="function")return B.z
t=Object.getPrototypeOf(a)
if(t==null)return B.j
if(t===Object.prototype)return B.j
if(typeof r=="function"){p=$.ca
if(p==null)p=$.ca=v.getIsolateTag("_$dart_js")
Object.defineProperty(r,p,{value:B.e,enumerable:false,writable:true,configurable:true})
return B.e}return B.e},
ei(a,b){if(a<0||a>4294967295)throw A.d(A.af(a,0,4294967295,"length",null))
return J.ej(new Array(a),b)},
ej(a,b){var t=A.q(a,b.h("n<0>"))
t.$flags=1
return t},
a8(a){if(typeof a=="number"){if(Math.floor(a)==a)return J.at.prototype
return J.bk.prototype}if(typeof a=="string")return J.aw.prototype
if(a==null)return J.au.prototype
if(typeof a=="boolean")return J.bj.prototype
if(Array.isArray(a))return J.n.prototype
if(typeof a!="object"){if(typeof a=="function")return J.I.prototype
if(typeof a=="symbol")return J.ae.prototype
if(typeof a=="bigint")return J.ad.prototype
return a}if(a instanceof A.h)return a
return J.cl(a)},
cR(a){if(typeof a=="string")return J.aw.prototype
if(a==null)return a
if(Array.isArray(a))return J.n.prototype
if(typeof a!="object"){if(typeof a=="function")return J.I.prototype
if(typeof a=="symbol")return J.ae.prototype
if(typeof a=="bigint")return J.ad.prototype
return a}if(a instanceof A.h)return a
return J.cl(a)},
cS(a){if(a==null)return a
if(Array.isArray(a))return J.n.prototype
if(typeof a!="object"){if(typeof a=="function")return J.I.prototype
if(typeof a=="symbol")return J.ae.prototype
if(typeof a=="bigint")return J.ad.prototype
return a}if(a instanceof A.h)return a
return J.cl(a)},
fu(a){if(a==null)return a
if(typeof a!="object"){if(typeof a=="function")return J.I.prototype
if(typeof a=="symbol")return J.ae.prototype
if(typeof a=="bigint")return J.ad.prototype
return a}if(a instanceof A.h)return a
return J.cl(a)},
bO(a,b){if(a==null)return b==null
if(typeof a!="object")return b!=null&&a===b
return J.a8(a).B(a,b)},
e6(a,b,c){return J.fu(a).a6(a,b,c)},
d_(a,b){return J.cS(a).D(a,b)},
z(a){return J.a8(a).gp(a)},
d0(a){return J.cS(a).gq(a)},
ar(a){return J.cR(a).gj(a)},
e7(a){return J.a8(a).gt(a)},
e8(a,b,c){return J.cS(a).G(a,b,c)},
b7(a){return J.a8(a).i(a)},
bh:function bh(){},
bj:function bj(){},
au:function au(){},
ax:function ax(){},
S:function S(){},
bv:function bv(){},
aN:function aN(){},
I:function I(){},
ad:function ad(){},
ae:function ae(){},
n:function n(a){this.$ti=a},
bi:function bi(){},
bV:function bV(a){this.$ti=a},
X:function X(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
av:function av(){},
at:function at(){},
bk:function bk(){},
aw:function aw(){}},A={cA:function cA(){},
ek(a){return new A.ay("Field '"+a+"' has not been initialized.")},
T(a,b){a=a+b&536870911
a=a+((a&524287)<<10)&536870911
return a^a>>>6},
cG(a){a=a+((a&67108863)<<3)&536870911
a^=a>>>11
return a+((a&16383)<<15)&536870911},
di(a,b,c){return A.cG(A.T(A.T(c,a),b))},
fo(a,b,c){return a},
cV(a){var t,s
for(t=$.C.length,s=0;s<t;++s)if(a===$.C[s])return!0
return!1},
ex(a,b,c,d){A.c1(b,"start")
if(c!=null){A.c1(c,"end")
if(b>c)A.aq(A.af(b,0,c,"start",null))}return new A.aL(a,b,c,d.h("aL<0>"))},
eo(a,b,c,d){if(u.V.b(a))return new A.Y(a,b,c.h("@<0>").u(d).h("Y<1,2>"))
return new A.J(a,b,c.h("@<0>").u(d).h("J<1,2>"))},
eg(){return new A.aK("No element")},
ay:function ay(a){this.a=a},
c4:function c4(){},
e:function e(){},
B:function B(){},
aL:function aL(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.$ti=d},
a2:function a2(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
J:function J(a,b,c){this.a=a
this.b=b
this.$ti=c},
Y:function Y(a,b,c){this.a=a
this.b=b
this.$ti=c},
aA:function aA(a,b,c){var _=this
_.a=null
_.b=a
_.c=b
_.$ti=c},
K:function K(a,b,c){this.a=a
this.b=b
this.$ti=c},
aP:function aP(a,b,c){this.a=a
this.b=b
this.$ti=c},
aQ:function aQ(a,b,c){this.a=a
this.b=b
this.$ti=c},
w:function w(){},
dV(a){var t=v.mangledGlobalNames[a]
if(t!=null)return t
return"minified:"+a},
h4(a,b){var t
if(b!=null){t=b.x
if(t!=null)return t}return u.p.b(a)},
l(a){var t
if(typeof a=="string")return a
if(typeof a=="number"){if(a!==0)return""+a}else if(!0===a)return"true"
else if(!1===a)return"false"
else if(a==null)return"null"
t=J.b7(a)
return t},
bw(a){var t,s=$.dd
if(s==null)s=$.dd=Symbol("identityHashCode")
t=a[s]
if(t==null){t=Math.random()*0x3fffffff|0
a[s]=t}return t},
bx(a){var t,s,r,q
if(a instanceof A.h)return A.x(A.W(a),null)
t=J.a8(a)
if(t===B.y||t===B.A||u.o.b(a)){s=B.f(a)
if(s!=="Object"&&s!=="")return s
r=a.constructor
if(typeof r=="function"){q=r.name
if(typeof q=="string"&&q!=="Object"&&q!=="")return q}}return A.x(A.W(a),null)},
de(a){var t,s,r
if(a==null||typeof a=="number"||A.ch(a))return J.b7(a)
if(typeof a=="string")return JSON.stringify(a)
if(a instanceof A.y)return a.i(0)
if(a instanceof A.a6)return a.a5(!0)
t=$.e5()
for(s=0;s<1;++s){r=t[s].aB(a)
if(r!=null)return r}return"Instance of '"+A.bx(a)+"'"},
dc(a){var t,s,r,q,p=a.length
if(p<=500)return String.fromCharCode.apply(null,a)
for(t="",s=0;s<p;s=r){r=s+500
q=r<p?r:p
t+=String.fromCharCode.apply(null,a.slice(s,q))}return t},
er(a){var t,s,r,q=A.q([],u.t)
for(t=a.length,s=0;s<a.length;a.length===t||(0,A.bN)(a),++s){r=a[s]
if(!A.ci(r))throw A.d(A.bL(r))
if(r<=65535)B.b.n(q,r)
else if(r<=1114111){B.b.n(q,55296+(B.a.a3(r-65536,10)&1023))
B.b.n(q,56320+(r&1023))}else throw A.d(A.bL(r))}return A.dc(q)},
eq(a){var t,s,r
for(t=a.length,s=0;s<t;++s){r=a[s]
if(!A.ci(r))throw A.d(A.bL(r))
if(r<0)throw A.d(A.bL(r))
if(r>65535)return A.er(a)}return A.dc(a)},
b(a,b){if(a==null)J.ar(a)
throw A.d(A.bM(a,b))},
bM(a,b){var t,s="index"
if(!A.ci(b))return new A.P(!0,b,s,null)
t=J.ar(a)
if(b<0||b>=t)return A.cy(b,t,a,s)
return A.es(b,s)},
bL(a){return new A.P(!0,a,null,null)},
d(a){return A.r(a,new Error())},
r(a,b){var t
if(a==null)a=new A.aM()
b.dartException=a
t=A.fM
if("defineProperty" in Object){Object.defineProperty(b,"message",{get:t})
b.name=""}else b.toString=t
return b},
fM(){return J.b7(this.dartException)},
aq(a,b){throw A.r(a,b==null?new Error():b)},
b6(a,b,c){var t
if(b==null)b=0
if(c==null)c=0
t=Error()
A.aq(A.eY(a,b,c),t)},
eY(a,b,c){var t,s,r,q,p,o,n,m,l
if(typeof b=="string")t=b
else{s="[]=;add;removeWhere;retainWhere;removeRange;setRange;setInt8;setInt16;setInt32;setUint8;setUint16;setUint32;setFloat32;setFloat64".split(";")
r=s.length
q=b
if(q>r){c=q/r|0
q%=r}t=s[q]}p=typeof c=="string"?c:"modify;remove from;add to".split(";")[c]
o=u.j.b(a)?"list":"ByteData"
n=a.$flags|0
m="a "
if((n&4)!==0)l="constant "
else if((n&2)!==0){l="unmodifiable "
m="an "}else l=(n&1)!==0?"fixed-length ":""
return new A.aO("'"+t+"': Cannot "+p+" "+m+l+o)},
bN(a){throw A.d(A.Q(a))},
L(a){var t,s,r,q,p,o
a=A.fJ(a.replace(String({}),"$receiver$"))
t=a.match(/\\\$[a-zA-Z]+\\\$/g)
if(t==null)t=A.q([],u.s)
s=t.indexOf("\\$arguments\\$")
r=t.indexOf("\\$argumentsExpr\\$")
q=t.indexOf("\\$expr\\$")
p=t.indexOf("\\$method\\$")
o=t.indexOf("\\$receiver\\$")
return new A.c5(a.replace(new RegExp("\\\\\\$arguments\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$argumentsExpr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$expr\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$method\\\\\\$","g"),"((?:x|[^x])*)").replace(new RegExp("\\\\\\$receiver\\\\\\$","g"),"((?:x|[^x])*)"),s,r,q,p,o)},
c6(a){return function($expr$){var $argumentsExpr$="$arguments$"
try{$expr$.$method$($argumentsExpr$)}catch(t){return t.message}}(a)},
dj(a){return function($expr$){try{$expr$.$method$}catch(t){return t.message}}(a)},
cB(a,b){var t=b==null,s=t?null:b.method
return new A.bl(a,s,t?null:b.receiver)},
fN(a){if(a==null)return new A.c_(a)
if(typeof a!=="object")return a
if("dartException" in a)return A.aa(a,a.dartException)
return A.fn(a)},
aa(a,b){if(u.C.b(b))if(b.$thrownJsError==null)b.$thrownJsError=a
return b},
fn(a){var t,s,r,q,p,o,n,m,l,k,j,i,h
if(!("message" in a))return a
t=a.message
if("number" in a&&typeof a.number=="number"){s=a.number
r=s&65535
if((B.a.a3(s,16)&8191)===10)switch(r){case 438:return A.aa(a,A.cB(A.l(t)+" (Error "+r+")",null))
case 445:case 5007:A.l(t)
return A.aa(a,new A.aG())}}if(a instanceof TypeError){q=$.dW()
p=$.dX()
o=$.dY()
n=$.dZ()
m=$.e1()
l=$.e2()
k=$.e0()
$.e_()
j=$.e4()
i=$.e3()
h=q.A(t)
if(h!=null)return A.aa(a,A.cB(A.ak(t),h))
else{h=p.A(t)
if(h!=null){h.method="call"
return A.aa(a,A.cB(A.ak(t),h))}else if(o.A(t)!=null||n.A(t)!=null||m.A(t)!=null||l.A(t)!=null||k.A(t)!=null||n.A(t)!=null||j.A(t)!=null||i.A(t)!=null){A.ak(t)
return A.aa(a,new A.aG())}}return A.aa(a,new A.bE(typeof t=="string"?t:""))}if(a instanceof RangeError){if(typeof t=="string"&&t.indexOf("call stack")!==-1)return new A.aJ()
t=function(b){try{return String(b)}catch(g){}return null}(a)
return A.aa(a,new A.P(!1,null,null,typeof t=="string"?t.replace(/^RangeError:\s*/,""):t))}if(typeof InternalError=="function"&&a instanceof InternalError)if(typeof t=="string"&&t==="too much recursion")return new A.aJ()
return a},
cu(a){if(a==null)return J.z(a)
if(typeof a=="object")return A.bw(a)
return J.z(a)},
ft(a,b){var t,s,r,q=a.length
for(t=0;t<q;t=r){s=t+1
r=s+1
b.v(0,a[t],a[s])}return b},
ef(a1){var t,s,r,q,p,o,n,m,l,k,j=a1.co,i=a1.iS,h=a1.iI,g=a1.nDA,f=a1.aI,e=a1.fs,d=a1.cs,c=e[0],b=d[0],a=j[c],a0=a1.fT
a0.toString
t=i?Object.create(new A.bz().constructor.prototype):Object.create(new A.ac(null,null).constructor.prototype)
t.$initialize=t.constructor
s=i?function static_tear_off(){this.$initialize()}:function tear_off(a2,a3){this.$initialize(a2,a3)}
t.constructor=s
s.prototype=t
t.$_name=c
t.$_target=a
r=!i
if(r)q=A.d5(c,a,h,g)
else{t.$static_name=c
q=a}t.$S=A.eb(a0,i,h)
t[b]=q
for(p=q,o=1;o<e.length;++o){n=e[o]
if(typeof n=="string"){m=j[n]
l=n
n=m}else l=""
k=d[o]
if(k!=null){if(r)n=A.d5(l,n,h,g)
t[k]=n}if(o===f)p=n}t.$C=p
t.$R=a1.rC
t.$D=a1.dV
return s},
eb(a,b,c){if(typeof a=="number")return a
if(typeof a=="string"){if(b)throw A.d("Cannot compute signature for static tearoff.")
return function(d,e){return function(){return e(this,d)}}(a,A.e9)}throw A.d("Error in functionType of tearoff")},
ec(a,b,c,d){var t=A.d4
switch(b?-1:a){case 0:return function(e,f){return function(){return f(this)[e]()}}(c,t)
case 1:return function(e,f){return function(g){return f(this)[e](g)}}(c,t)
case 2:return function(e,f){return function(g,h){return f(this)[e](g,h)}}(c,t)
case 3:return function(e,f){return function(g,h,i){return f(this)[e](g,h,i)}}(c,t)
case 4:return function(e,f){return function(g,h,i,j){return f(this)[e](g,h,i,j)}}(c,t)
case 5:return function(e,f){return function(g,h,i,j,k){return f(this)[e](g,h,i,j,k)}}(c,t)
default:return function(e,f){return function(){return e.apply(f(this),arguments)}}(d,t)}},
d5(a,b,c,d){if(c)return A.ee(a,b,d)
return A.ec(b.length,d,a,b)},
ed(a,b,c,d){var t=A.d4,s=A.ea
switch(b?-1:a){case 0:throw A.d(new A.by("Intercepted function with no arguments."))
case 1:return function(e,f,g){return function(){return f(this)[e](g(this))}}(c,s,t)
case 2:return function(e,f,g){return function(h){return f(this)[e](g(this),h)}}(c,s,t)
case 3:return function(e,f,g){return function(h,i){return f(this)[e](g(this),h,i)}}(c,s,t)
case 4:return function(e,f,g){return function(h,i,j){return f(this)[e](g(this),h,i,j)}}(c,s,t)
case 5:return function(e,f,g){return function(h,i,j,k){return f(this)[e](g(this),h,i,j,k)}}(c,s,t)
case 6:return function(e,f,g){return function(h,i,j,k,l){return f(this)[e](g(this),h,i,j,k,l)}}(c,s,t)
default:return function(e,f,g){return function(){var r=[g(this)]
Array.prototype.push.apply(r,arguments)
return e.apply(f(this),r)}}(d,s,t)}},
ee(a,b,c){var t,s
if($.d2==null)$.d2=A.d1("interceptor")
if($.d3==null)$.d3=A.d1("receiver")
t=b.length
s=A.ed(t,c,a,b)
return s},
cP(a){return A.ef(a)},
e9(a,b){return A.b5(v.typeUniverse,A.W(a.a),b)},
d4(a){return a.a},
ea(a){return a.b},
d1(a){var t,s,r,q=new A.ac("receiver","interceptor"),p=Object.getOwnPropertyNames(q)
p.$flags=1
t=p
for(p=t.length,s=0;s<p;++s){r=t[s]
if(q[r]===a)return r}throw A.d(A.cw("Field name "+a+" not found."))},
fv(a){return v.getIsolateTag(a)},
h3(a,b,c){Object.defineProperty(a,b,{value:c,enumerable:false,writable:true,configurable:true})},
fE(a){var t,s,r,q,p,o=A.ak($.dP.$1(a)),n=$.ck[o]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.cp[o]
if(t!=null)return t
s=v.interceptorsByTag[o]
if(s==null){r=A.dD($.dM.$2(a,o))
if(r!=null){n=$.ck[r]
if(n!=null){Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}t=$.cp[r]
if(t!=null)return t
s=v.interceptorsByTag[r]
o=r}}if(s==null)return null
t=s.prototype
q=o[0]
if(q==="!"){n=A.ct(t)
$.ck[o]=n
Object.defineProperty(a,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
return n.i}if(q==="~"){$.cp[o]=t
return t}if(q==="-"){p=A.ct(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}if(q==="+")return A.dT(a,t)
if(q==="*")throw A.d(A.dk(o))
if(v.leafTags[o]===true){p=A.ct(t)
Object.defineProperty(Object.getPrototypeOf(a),v.dispatchPropertyName,{value:p,enumerable:false,writable:true,configurable:true})
return p.i}else return A.dT(a,t)},
dT(a,b){var t=Object.getPrototypeOf(a)
Object.defineProperty(t,v.dispatchPropertyName,{value:J.cX(b,t,null,null),enumerable:false,writable:true,configurable:true})
return b},
ct(a){return J.cX(a,!1,null,!!a.$iA)},
fG(a,b,c){var t=b.prototype
if(v.leafTags[a]===true)return A.ct(t)
else return J.cX(t,c,null,null)},
fz(){if(!0===$.cU)return
$.cU=!0
A.fA()},
fA(){var t,s,r,q,p,o,n,m
$.ck=Object.create(null)
$.cp=Object.create(null)
A.fy()
t=v.interceptorsByTag
s=Object.getOwnPropertyNames(t)
if(typeof window!="undefined"){window
r=function(){}
for(q=0;q<s.length;++q){p=s[q]
o=$.dU.$1(p)
if(o!=null){n=A.fG(p,t[p],o)
if(n!=null){Object.defineProperty(o,v.dispatchPropertyName,{value:n,enumerable:false,writable:true,configurable:true})
r.prototype=o}}}}for(q=0;q<s.length;++q){p=s[q]
if(/^[A-Za-z_]/.test(p)){m=t[p]
t["!"+p]=m
t["~"+p]=m
t["-"+p]=m
t["+"+p]=m
t["*"+p]=m}}},
fy(){var t,s,r,q,p,o,n=B.m()
n=A.an(B.n,A.an(B.o,A.an(B.h,A.an(B.h,A.an(B.p,A.an(B.q,A.an(B.r(B.f),n)))))))
if(typeof dartNativeDispatchHooksTransformer!="undefined"){t=dartNativeDispatchHooksTransformer
if(typeof t=="function")t=[t]
if(Array.isArray(t))for(s=0;s<t.length;++s){r=t[s]
if(typeof r=="function")n=r(n)||n}}q=n.getTag
p=n.getUnknownTag
o=n.prototypeForTag
$.dP=new A.cm(q)
$.dM=new A.cn(p)
$.dU=new A.co(o)},
an(a,b){return a(b)||b},
fq(a,b){var t=b.length,s=v.rttc[""+t+";"+a]
if(s==null)return null
if(t===0)return s
if(t===s.length)return s.apply(null,b)
return s(b)},
fJ(a){if(/[[\]{}()*+?.\\^$|]/.test(a))return a.replace(/[[\]{}()*+?.\\^$|]/g,"\\$&")
return a},
b0:function b0(a,b){this.a=a
this.b=b},
bg:function bg(){},
a_:function a_(a,b){this.a=a
this.$ti=b},
aI:function aI(){},
c5:function c5(a,b,c,d,e,f){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e
_.f=f},
aG:function aG(){},
bl:function bl(a,b,c){this.a=a
this.b=b
this.c=c},
bE:function bE(a){this.a=a},
c_:function c_(a){this.a=a},
y:function y(){},
bb:function bb(){},
bB:function bB(){},
bz:function bz(){},
ac:function ac(a,b){this.a=a
this.b=b},
by:function by(a){this.a=a},
a0:function a0(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
bY:function bY(a,b){this.a=a
this.b=b
this.c=null},
a1:function a1(a,b){this.a=a
this.$ti=b},
az:function az(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=null
_.$ti=d},
cm:function cm(a){this.a=a},
cn:function cn(a){this.a=a},
co:function co(a){this.a=a},
a6:function a6(){},
ah:function ah(){},
dE(a){return a},
ep(a,b,c){var t=new DataView(a,b,c)
return t},
a7(a,b,c){if(a>>>0!==a||a>=c)throw A.d(A.bM(b,a))},
a3:function a3(){},
aD:function aD(){},
bK:function bK(a){this.a=a},
bn:function bn(){},
v:function v(){},
aB:function aB(){},
aC:function aC(){},
bo:function bo(){},
bp:function bp(){},
bq:function bq(){},
br:function br(){},
bs:function bs(){},
bt:function bt(){},
bu:function bu(){},
aE:function aE(){},
F:function F(){},
aX:function aX(){},
aY:function aY(){},
aZ:function aZ(){},
b_:function b_(){},
cE(a,b){var t=b.c
return t==null?b.c=A.b3(a,"d6",[b.x]):t},
dg(a){var t=a.w
if(t===6||t===7)return A.dg(a.x)
return t===11||t===12},
eu(a){return a.as},
cQ(a){return A.cd(v.typeUniverse,a,!1)},
fC(a,b){var t,s,r,q,p
if(a==null)return null
t=b.y
s=a.Q
if(s==null)s=a.Q=new Map()
r=b.as
q=s.get(r)
if(q!=null)return q
p=A.V(v.typeUniverse,a.x,t,0)
s.set(r,p)
return p},
V(a0,a1,a2,a3){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a=a1.w
switch(a){case 5:case 1:case 2:case 3:case 4:return a1
case 6:t=a1.x
s=A.V(a0,t,a2,a3)
if(s===t)return a1
return A.dw(a0,s,!0)
case 7:t=a1.x
s=A.V(a0,t,a2,a3)
if(s===t)return a1
return A.dv(a0,s,!0)
case 8:r=a1.y
q=A.am(a0,r,a2,a3)
if(q===r)return a1
return A.b3(a0,a1.x,q)
case 9:p=a1.x
o=A.V(a0,p,a2,a3)
n=a1.y
m=A.am(a0,n,a2,a3)
if(o===p&&m===n)return a1
return A.cJ(a0,o,m)
case 10:l=a1.x
k=a1.y
j=A.am(a0,k,a2,a3)
if(j===k)return a1
return A.dx(a0,l,j)
case 11:i=a1.x
h=A.V(a0,i,a2,a3)
g=a1.y
f=A.fk(a0,g,a2,a3)
if(h===i&&f===g)return a1
return A.du(a0,h,f)
case 12:e=a1.y
a3+=e.length
d=A.am(a0,e,a2,a3)
p=a1.x
o=A.V(a0,p,a2,a3)
if(d===e&&o===p)return a1
return A.cK(a0,o,d,!0)
case 13:c=a1.x
if(c<a3)return a1
b=a2[c-a3]
if(b==null)return a1
return b
default:throw A.d(A.b9("Attempted to substitute unexpected RTI kind "+a))}},
am(a,b,c,d){var t,s,r,q,p=b.length,o=A.ce(p)
for(t=!1,s=0;s<p;++s){r=b[s]
q=A.V(a,r,c,d)
if(q!==r)t=!0
o[s]=q}return t?o:b},
fl(a,b,c,d){var t,s,r,q,p,o,n=b.length,m=A.ce(n)
for(t=!1,s=0;s<n;s+=3){r=b[s]
q=b[s+1]
p=b[s+2]
o=A.V(a,p,c,d)
if(o!==p)t=!0
m.splice(s,3,r,q,o)}return t?m:b},
fk(a,b,c,d){var t,s=b.a,r=A.am(a,s,c,d),q=b.b,p=A.am(a,q,c,d),o=b.c,n=A.fl(a,o,c,d)
if(r===s&&p===q&&n===o)return b
t=new A.bG()
t.a=r
t.b=p
t.c=n
return t},
q(a,b){a[v.arrayRti]=b
return a},
cj(a){var t=a.$S
if(t!=null){if(typeof t=="number")return A.fx(t)
return a.$S()}return null},
fB(a,b){var t
if(A.dg(b))if(a instanceof A.y){t=A.cj(a)
if(t!=null)return t}return A.W(a)},
W(a){if(a instanceof A.h)return A.al(a)
if(Array.isArray(a))return A.M(a)
return A.cN(J.a8(a))},
M(a){var t=a[v.arrayRti],s=u.r
if(t==null)return s
if(t.constructor!==s.constructor)return s
return t},
al(a){var t=a.$ti
return t!=null?t:A.cN(a)},
cN(a){var t=a.constructor,s=t.$ccache
if(s!=null)return s
return A.f4(a,t)},
f4(a,b){var t=a instanceof A.y?Object.getPrototypeOf(Object.getPrototypeOf(a)).constructor:b,s=A.eN(v.typeUniverse,t.name)
b.$ccache=s
return s},
fx(a){var t,s=v.types,r=s[a]
if(typeof r=="string"){t=A.cd(v.typeUniverse,r,!1)
s[a]=t
return t}return r},
fw(a){return A.N(A.al(a))},
cT(a){var t=A.cj(a)
return A.N(t==null?A.W(a):t)},
cO(a){var t
if(a instanceof A.a6)return A.fr(a.$r,a.a2())
t=a instanceof A.y?A.cj(a):null
if(t!=null)return t
if(u.l.b(a))return J.e7(a).a
if(Array.isArray(a))return A.M(a)
return A.W(a)},
N(a){var t=a.r
return t==null?a.r=new A.cc(a):t},
fr(a,b){var t,s,r=b,q=r.length
if(q===0)return u.F
if(0>=q)return A.b(r,0)
t=A.b5(v.typeUniverse,A.cO(r[0]),"@<0>")
for(s=1;s<q;++s){if(!(s<r.length))return A.b(r,s)
t=A.dy(v.typeUniverse,t,A.cO(r[s]))}return A.b5(v.typeUniverse,t,a)},
H(a){return A.N(A.cd(v.typeUniverse,a,!1))},
f3(a){var t=this
t.b=A.fj(t)
return t.b(a)},
fj(a){var t,s,r,q,p
if(a===u.K)return A.fa
if(A.a9(a))return A.fe
t=a.w
if(t===6)return A.f1
if(t===1)return A.dJ
if(t===7)return A.f5
s=A.fi(a)
if(s!=null)return s
if(t===8){r=a.x
if(a.y.every(A.a9)){a.f="$i"+r
if(r==="j")return A.f8
if(a===u.m)return A.f7
return A.fd}}else if(t===10){q=A.fq(a.x,a.y)
p=q==null?A.dJ:q
return p==null?A.dC(p):p}return A.f_},
fi(a){if(a.w===8){if(a===u.S)return A.ci
if(a===u.i||a===u.H)return A.f9
if(a===u.N)return A.fc
if(a===u.y)return A.ch}return null},
f2(a){var t=this,s=A.eZ
if(A.a9(t))s=A.eV
else if(t===u.K)s=A.dC
else if(A.ap(t)){s=A.f0
if(t===u.a3)s=A.eS
else if(t===u.w)s=A.dD
else if(t===u.x)s=A.eQ
else if(t===u.ae)s=A.dB
else if(t===u.I)s=A.eR
else if(t===u.G)s=A.eU}else if(t===u.S)s=A.aj
else if(t===u.N)s=A.ak
else if(t===u.y)s=A.eP
else if(t===u.H)s=A.cM
else if(t===u.i)s=A.cL
else if(t===u.m)s=A.eT
t.a=s
return t.a(a)},
f_(a){var t=this
if(a==null)return A.ap(t)
return A.dQ(v.typeUniverse,A.fB(a,t),t)},
f1(a){if(a==null)return!0
return this.x.b(a)},
fd(a){var t,s=this
if(a==null)return A.ap(s)
t=s.f
if(a instanceof A.h)return!!a[t]
return!!J.a8(a)[t]},
f8(a){var t,s=this
if(a==null)return A.ap(s)
if(typeof a!="object")return!1
if(Array.isArray(a))return!0
t=s.f
if(a instanceof A.h)return!!a[t]
return!!J.a8(a)[t]},
f7(a){var t=this
if(a==null)return!1
if(typeof a=="object"){if(a instanceof A.h)return!!a[t.f]
return!0}if(typeof a=="function")return!0
return!1},
dI(a){if(typeof a=="object"){if(a instanceof A.h)return u.m.b(a)
return!0}if(typeof a=="function")return!0
return!1},
eZ(a){var t=this
if(a==null){if(A.ap(t))return a}else if(t.b(a))return a
throw A.r(A.dF(a,t),new Error())},
f0(a){var t=this
if(a==null||t.b(a))return a
throw A.r(A.dF(a,t),new Error())},
dF(a,b){return new A.ai("TypeError: "+A.dl(a,A.x(b,null)))},
dN(a,b,c,d){if(A.dQ(v.typeUniverse,a,b))return a
throw A.r(A.eF("The type argument '"+A.x(a,null)+"' is not a subtype of the type variable bound '"+A.x(b,null)+"' of type variable '"+c+"' in '"+d+"'."),new Error())},
dl(a,b){return A.bQ(a)+": type '"+A.x(A.cO(a),null)+"' is not a subtype of type '"+b+"'"},
eF(a){return new A.ai("TypeError: "+a)},
E(a,b){return new A.ai("TypeError: "+A.dl(a,b))},
f5(a){var t=this
return t.x.b(a)||A.cE(v.typeUniverse,t).b(a)},
fa(a){return a!=null},
dC(a){if(a!=null)return a
throw A.r(A.E(a,"Object"),new Error())},
fe(a){return!0},
eV(a){return a},
dJ(a){return!1},
ch(a){return!0===a||!1===a},
eP(a){if(!0===a)return!0
if(!1===a)return!1
throw A.r(A.E(a,"bool"),new Error())},
eQ(a){if(!0===a)return!0
if(!1===a)return!1
if(a==null)return a
throw A.r(A.E(a,"bool?"),new Error())},
cL(a){if(typeof a=="number")return a
throw A.r(A.E(a,"double"),new Error())},
eR(a){if(typeof a=="number")return a
if(a==null)return a
throw A.r(A.E(a,"double?"),new Error())},
ci(a){return typeof a=="number"&&Math.floor(a)===a},
aj(a){if(typeof a=="number"&&Math.floor(a)===a)return a
throw A.r(A.E(a,"int"),new Error())},
eS(a){if(typeof a=="number"&&Math.floor(a)===a)return a
if(a==null)return a
throw A.r(A.E(a,"int?"),new Error())},
f9(a){return typeof a=="number"},
cM(a){if(typeof a=="number")return a
throw A.r(A.E(a,"num"),new Error())},
dB(a){if(typeof a=="number")return a
if(a==null)return a
throw A.r(A.E(a,"num?"),new Error())},
fc(a){return typeof a=="string"},
ak(a){if(typeof a=="string")return a
throw A.r(A.E(a,"String"),new Error())},
dD(a){if(typeof a=="string")return a
if(a==null)return a
throw A.r(A.E(a,"String?"),new Error())},
eT(a){if(A.dI(a))return a
throw A.r(A.E(a,"JSObject"),new Error())},
eU(a){if(a==null)return a
if(A.dI(a))return a
throw A.r(A.E(a,"JSObject?"),new Error())},
dL(a,b){var t,s,r
for(t="",s="",r=0;r<a.length;++r,s=", ")t+=s+A.x(a[r],b)
return t},
fh(a,b){var t,s,r,q,p,o,n=a.x,m=a.y
if(""===n)return"("+A.dL(m,b)+")"
t=m.length
s=n.split(",")
r=s.length-t
for(q="(",p="",o=0;o<t;++o,p=", "){q+=p
if(r===0)q+="{"
q+=A.x(m[o],b)
if(r>=0)q+=" "+s[r];++r}return q+"})"},
dG(a2,a3,a4){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0=", ",a1=null
if(a4!=null){t=a4.length
if(a3==null)a3=A.q([],u.s)
else a1=a3.length
s=a3.length
for(r=t;r>0;--r)B.b.n(a3,"T"+(s+r))
for(q=u.Q,p="<",o="",r=0;r<t;++r,o=a0){n=a3.length
m=n-1-r
if(!(m>=0))return A.b(a3,m)
p=p+o+a3[m]
l=a4[r]
k=l.w
if(!(k===2||k===3||k===4||k===5||l===q))p+=" extends "+A.x(l,a3)}p+=">"}else p=""
q=a2.x
j=a2.y
i=j.a
h=i.length
g=j.b
f=g.length
e=j.c
d=e.length
c=A.x(q,a3)
for(b="",a="",r=0;r<h;++r,a=a0)b+=a+A.x(i[r],a3)
if(f>0){b+=a+"["
for(a="",r=0;r<f;++r,a=a0)b+=a+A.x(g[r],a3)
b+="]"}if(d>0){b+=a+"{"
for(a="",r=0;r<d;r+=3,a=a0){b+=a
if(e[r+1])b+="required "
b+=A.x(e[r+2],a3)+" "+e[r]}b+="}"}if(a1!=null){a3.toString
a3.length=a1}return p+"("+b+") => "+c},
x(a,b){var t,s,r,q,p,o,n,m=a.w
if(m===5)return"erased"
if(m===2)return"dynamic"
if(m===3)return"void"
if(m===1)return"Never"
if(m===4)return"any"
if(m===6){t=a.x
s=A.x(t,b)
r=t.w
return(r===11||r===12?"("+s+")":s)+"?"}if(m===7)return"FutureOr<"+A.x(a.x,b)+">"
if(m===8){q=A.fm(a.x)
p=a.y
return p.length>0?q+("<"+A.dL(p,b)+">"):q}if(m===10)return A.fh(a,b)
if(m===11)return A.dG(a,b,null)
if(m===12)return A.dG(a.x,b,a.y)
if(m===13){o=a.x
n=b.length
o=n-1-o
if(!(o>=0&&o<n))return A.b(b,o)
return b[o]}return"?"},
fm(a){var t=v.mangledGlobalNames[a]
if(t!=null)return t
return"minified:"+a},
eO(a,b){var t=a.tR[b]
while(typeof t=="string")t=a.tR[t]
return t},
eN(a,b){var t,s,r,q,p,o=a.eT,n=o[b]
if(n==null)return A.cd(a,b,!1)
else if(typeof n=="number"){t=n
s=A.b4(a,5,"#")
r=A.ce(t)
for(q=0;q<t;++q)r[q]=s
p=A.b3(a,b,r)
o[b]=p
return p}else return n},
eM(a,b){return A.dz(a.tR,b)},
eL(a,b){return A.dz(a.eT,b)},
cd(a,b,c){var t,s=a.eC,r=s.get(b)
if(r!=null)return r
t=A.ds(A.dq(a,null,b,!1))
s.set(b,t)
return t},
b5(a,b,c){var t,s,r=b.z
if(r==null)r=b.z=new Map()
t=r.get(c)
if(t!=null)return t
s=A.ds(A.dq(a,b,c,!0))
r.set(c,s)
return s},
dy(a,b,c){var t,s,r,q=b.Q
if(q==null)q=b.Q=new Map()
t=c.as
s=q.get(t)
if(s!=null)return s
r=A.cJ(a,b,c.w===9?c.y:[c])
q.set(t,r)
return r},
U(a,b){b.a=A.f2
b.b=A.f3
return b},
b4(a,b,c){var t,s,r=a.eC.get(c)
if(r!=null)return r
t=new A.G(null,null)
t.w=b
t.as=c
s=A.U(a,t)
a.eC.set(c,s)
return s},
dw(a,b,c){var t,s=b.as+"?",r=a.eC.get(s)
if(r!=null)return r
t=A.eJ(a,b,s,c)
a.eC.set(s,t)
return t},
eJ(a,b,c,d){var t,s,r
if(d){t=b.w
s=!0
if(!A.a9(b))if(!(b===u.P||b===u.T))if(t!==6)s=t===7&&A.ap(b.x)
if(s)return b
else if(t===1)return u.P}r=new A.G(null,null)
r.w=6
r.x=b
r.as=c
return A.U(a,r)},
dv(a,b,c){var t,s=b.as+"/",r=a.eC.get(s)
if(r!=null)return r
t=A.eH(a,b,s,c)
a.eC.set(s,t)
return t},
eH(a,b,c,d){var t,s
if(d){t=b.w
if(A.a9(b)||b===u.K)return b
else if(t===1)return A.b3(a,"d6",[b])
else if(b===u.P||b===u.T)return u.c}s=new A.G(null,null)
s.w=7
s.x=b
s.as=c
return A.U(a,s)},
eK(a,b){var t,s,r=""+b+"^",q=a.eC.get(r)
if(q!=null)return q
t=new A.G(null,null)
t.w=13
t.x=b
t.as=r
s=A.U(a,t)
a.eC.set(r,s)
return s},
b2(a){var t,s,r,q=a.length
for(t="",s="",r=0;r<q;++r,s=",")t+=s+a[r].as
return t},
eG(a){var t,s,r,q,p,o=a.length
for(t="",s="",r=0;r<o;r+=3,s=","){q=a[r]
p=a[r+1]?"!":":"
t+=s+q+p+a[r+2].as}return t},
b3(a,b,c){var t,s,r,q=b
if(c.length>0)q+="<"+A.b2(c)+">"
t=a.eC.get(q)
if(t!=null)return t
s=new A.G(null,null)
s.w=8
s.x=b
s.y=c
if(c.length>0)s.c=c[0]
s.as=q
r=A.U(a,s)
a.eC.set(q,r)
return r},
cJ(a,b,c){var t,s,r,q,p,o
if(b.w===9){t=b.x
s=b.y.concat(c)}else{s=c
t=b}r=t.as+(";<"+A.b2(s)+">")
q=a.eC.get(r)
if(q!=null)return q
p=new A.G(null,null)
p.w=9
p.x=t
p.y=s
p.as=r
o=A.U(a,p)
a.eC.set(r,o)
return o},
dx(a,b,c){var t,s,r="+"+(b+"("+A.b2(c)+")"),q=a.eC.get(r)
if(q!=null)return q
t=new A.G(null,null)
t.w=10
t.x=b
t.y=c
t.as=r
s=A.U(a,t)
a.eC.set(r,s)
return s},
du(a,b,c){var t,s,r,q,p,o=b.as,n=c.a,m=n.length,l=c.b,k=l.length,j=c.c,i=j.length,h="("+A.b2(n)
if(k>0){t=m>0?",":""
h+=t+"["+A.b2(l)+"]"}if(i>0){t=m>0?",":""
h+=t+"{"+A.eG(j)+"}"}s=o+(h+")")
r=a.eC.get(s)
if(r!=null)return r
q=new A.G(null,null)
q.w=11
q.x=b
q.y=c
q.as=s
p=A.U(a,q)
a.eC.set(s,p)
return p},
cK(a,b,c,d){var t,s=b.as+("<"+A.b2(c)+">"),r=a.eC.get(s)
if(r!=null)return r
t=A.eI(a,b,c,s,d)
a.eC.set(s,t)
return t},
eI(a,b,c,d,e){var t,s,r,q,p,o,n,m
if(e){t=c.length
s=A.ce(t)
for(r=0,q=0;q<t;++q){p=c[q]
if(p.w===1){s[q]=p;++r}}if(r>0){o=A.V(a,b,s,0)
n=A.am(a,c,s,0)
return A.cK(a,o,n,c!==n)}}m=new A.G(null,null)
m.w=12
m.x=b
m.y=c
m.as=d
return A.U(a,m)},
dq(a,b,c,d){return{u:a,e:b,r:c,s:[],p:0,n:d}},
ds(a){var t,s,r,q,p,o,n,m=a.r,l=a.s
for(t=m.length,s=0;s<t;){r=m.charCodeAt(s)
if(r>=48&&r<=57)s=A.eA(s+1,r,m,l)
else if((((r|32)>>>0)-97&65535)<26||r===95||r===36||r===124)s=A.dr(a,s,m,l,!1)
else if(r===46)s=A.dr(a,s,m,l,!0)
else{++s
switch(r){case 44:break
case 58:l.push(!1)
break
case 33:l.push(!0)
break
case 59:l.push(A.a5(a.u,a.e,l.pop()))
break
case 94:l.push(A.eK(a.u,l.pop()))
break
case 35:l.push(A.b4(a.u,5,"#"))
break
case 64:l.push(A.b4(a.u,2,"@"))
break
case 126:l.push(A.b4(a.u,3,"~"))
break
case 60:l.push(a.p)
a.p=l.length
break
case 62:A.eC(a,l)
break
case 38:A.eB(a,l)
break
case 63:q=a.u
l.push(A.dw(q,A.a5(q,a.e,l.pop()),a.n))
break
case 47:q=a.u
l.push(A.dv(q,A.a5(q,a.e,l.pop()),a.n))
break
case 40:l.push(-3)
l.push(a.p)
a.p=l.length
break
case 41:A.ez(a,l)
break
case 91:l.push(a.p)
a.p=l.length
break
case 93:p=l.splice(a.p)
A.dt(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-1)
break
case 123:l.push(a.p)
a.p=l.length
break
case 125:p=l.splice(a.p)
A.eE(a.u,a.e,p)
a.p=l.pop()
l.push(p)
l.push(-2)
break
case 43:o=m.indexOf("(",s)
l.push(m.substring(s,o))
l.push(-4)
l.push(a.p)
a.p=l.length
s=o+1
break
default:throw"Bad character "+r}}}n=l.pop()
return A.a5(a.u,a.e,n)},
eA(a,b,c,d){var t,s,r=b-48
for(t=c.length;a<t;++a){s=c.charCodeAt(a)
if(!(s>=48&&s<=57))break
r=r*10+(s-48)}d.push(r)
return a},
dr(a,b,c,d,e){var t,s,r,q,p,o,n=b+1
for(t=c.length;n<t;++n){s=c.charCodeAt(n)
if(s===46){if(e)break
e=!0}else{if(!((((s|32)>>>0)-97&65535)<26||s===95||s===36||s===124))r=s>=48&&s<=57
else r=!0
if(!r)break}}q=c.substring(b,n)
if(e){t=a.u
p=a.e
if(p.w===9)p=p.x
o=A.eO(t,p.x)[q]
if(o==null)A.aq('No "'+q+'" in "'+A.eu(p)+'"')
d.push(A.b5(t,p,o))}else d.push(q)
return n},
eC(a,b){var t,s=a.u,r=A.dp(a,b),q=b.pop()
if(typeof q=="string")b.push(A.b3(s,q,r))
else{t=A.a5(s,a.e,q)
switch(t.w){case 11:b.push(A.cK(s,t,r,a.n))
break
default:b.push(A.cJ(s,t,r))
break}}},
ez(a,b){var t,s,r,q=a.u,p=b.pop(),o=null,n=null
if(typeof p=="number")switch(p){case-1:o=b.pop()
break
case-2:n=b.pop()
break
default:b.push(p)
break}else b.push(p)
t=A.dp(a,b)
p=b.pop()
switch(p){case-3:p=b.pop()
if(o==null)o=q.sEA
if(n==null)n=q.sEA
s=A.a5(q,a.e,p)
r=new A.bG()
r.a=t
r.b=o
r.c=n
b.push(A.du(q,s,r))
return
case-4:b.push(A.dx(q,b.pop(),t))
return
default:throw A.d(A.b9("Unexpected state under `()`: "+A.l(p)))}},
eB(a,b){var t=b.pop()
if(0===t){b.push(A.b4(a.u,1,"0&"))
return}if(1===t){b.push(A.b4(a.u,4,"1&"))
return}throw A.d(A.b9("Unexpected extended operation "+A.l(t)))},
dp(a,b){var t=b.splice(a.p)
A.dt(a.u,a.e,t)
a.p=b.pop()
return t},
a5(a,b,c){if(typeof c=="string")return A.b3(a,c,a.sEA)
else if(typeof c=="number"){b.toString
return A.eD(a,b,c)}else return c},
dt(a,b,c){var t,s=c.length
for(t=0;t<s;++t)c[t]=A.a5(a,b,c[t])},
eE(a,b,c){var t,s=c.length
for(t=2;t<s;t+=3)c[t]=A.a5(a,b,c[t])},
eD(a,b,c){var t,s,r=b.w
if(r===9){if(c===0)return b.x
t=b.y
s=t.length
if(c<=s)return t[c-1]
c-=s
b=b.x
r=b.w}else if(c===0)return b
if(r!==8)throw A.d(A.b9("Indexed base must be an interface type"))
t=b.y
if(c<=t.length)return t[c-1]
throw A.d(A.b9("Bad index "+c+" for "+b.i(0)))},
dQ(a,b,c){var t,s=b.d
if(s==null)s=b.d=new Map()
t=s.get(c)
if(t==null){t=A.p(a,b,null,c,null)
s.set(c,t)}return t},
p(a,b,c,d,e){var t,s,r,q,p,o,n,m,l,k,j
if(b===d)return!0
if(A.a9(d))return!0
t=b.w
if(t===4)return!0
if(A.a9(b))return!1
if(b.w===1)return!0
s=t===13
if(s)if(A.p(a,c[b.x],c,d,e))return!0
r=d.w
q=u.P
if(b===q||b===u.T){if(r===7)return A.p(a,b,c,d.x,e)
return d===q||d===u.T||r===6}if(d===u.K){if(t===7)return A.p(a,b.x,c,d,e)
return t!==6}if(t===7){if(!A.p(a,b.x,c,d,e))return!1
return A.p(a,A.cE(a,b),c,d,e)}if(t===6)return A.p(a,q,c,d,e)&&A.p(a,b.x,c,d,e)
if(r===7){if(A.p(a,b,c,d.x,e))return!0
return A.p(a,b,c,A.cE(a,d),e)}if(r===6)return A.p(a,b,c,q,e)||A.p(a,b,c,d.x,e)
if(s)return!1
q=t!==11
if((!q||t===12)&&d===u.Z)return!0
p=t===10
if(p&&d===u.L)return!0
if(r===12){if(b===u.g)return!0
if(t!==12)return!1
o=b.y
n=d.y
m=o.length
if(m!==n.length)return!1
c=c==null?o:o.concat(c)
e=e==null?n:n.concat(e)
for(l=0;l<m;++l){k=o[l]
j=n[l]
if(!A.p(a,k,c,j,e)||!A.p(a,j,e,k,c))return!1}return A.dH(a,b.x,c,d.x,e)}if(r===11){if(b===u.g)return!0
if(q)return!1
return A.dH(a,b,c,d,e)}if(t===8){if(r!==8)return!1
return A.f6(a,b,c,d,e)}if(p&&r===10)return A.fb(a,b,c,d,e)
return!1},
dH(a2,a3,a4,a5,a6){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1
if(!A.p(a2,a3.x,a4,a5.x,a6))return!1
t=a3.y
s=a5.y
r=t.a
q=s.a
p=r.length
o=q.length
if(p>o)return!1
n=o-p
m=t.b
l=s.b
k=m.length
j=l.length
if(p+k<o+j)return!1
for(i=0;i<p;++i){h=r[i]
if(!A.p(a2,q[i],a6,h,a4))return!1}for(i=0;i<n;++i){h=m[i]
if(!A.p(a2,q[p+i],a6,h,a4))return!1}for(i=0;i<j;++i){h=m[n+i]
if(!A.p(a2,l[i],a6,h,a4))return!1}g=t.c
f=s.c
e=g.length
d=f.length
for(c=0,b=0;b<d;b+=3){a=f[b]
for(;;){if(c>=e)return!1
a0=g[c]
c+=3
if(a<a0)return!1
a1=g[c-2]
if(a0<a){if(a1)return!1
continue}h=f[b+1]
if(a1&&!h)return!1
h=g[c-1]
if(!A.p(a2,f[b+2],a6,h,a4))return!1
break}}while(c<e){if(g[c+1])return!1
c+=3}return!0},
f6(a,b,c,d,e){var t,s,r,q,p,o=b.x,n=d.x
while(o!==n){t=a.tR[o]
if(t==null)return!1
if(typeof t=="string"){o=t
continue}s=t[n]
if(s==null)return!1
r=s.length
q=r>0?new Array(r):v.typeUniverse.sEA
for(p=0;p<r;++p)q[p]=A.b5(a,b,s[p])
return A.dA(a,q,null,c,d.y,e)}return A.dA(a,b.y,null,c,d.y,e)},
dA(a,b,c,d,e,f){var t,s=b.length
for(t=0;t<s;++t)if(!A.p(a,b[t],d,e[t],f))return!1
return!0},
fb(a,b,c,d,e){var t,s=b.y,r=d.y,q=s.length
if(q!==r.length)return!1
if(b.x!==d.x)return!1
for(t=0;t<q;++t)if(!A.p(a,s[t],c,r[t],e))return!1
return!0},
ap(a){var t=a.w,s=!0
if(!(a===u.P||a===u.T))if(!A.a9(a))if(t!==6)s=t===7&&A.ap(a.x)
return s},
a9(a){var t=a.w
return t===2||t===3||t===4||t===5||a===u.Q},
dz(a,b){var t,s,r=Object.keys(b),q=r.length
for(t=0;t<q;++t){s=r[t]
a[s]=b[s]}},
ce(a){return a>0?new Array(a):v.typeUniverse.sEA},
G:function G(a,b){var _=this
_.a=a
_.b=b
_.r=_.f=_.d=_.c=null
_.w=0
_.as=_.Q=_.z=_.y=_.x=null},
bG:function bG(){this.c=this.b=this.a=null},
cc:function cc(a){this.a=a},
bF:function bF(){},
ai:function ai(a){this.a=a},
dm(a,b){var t=a[b]
return t===a?null:t},
dn(a,b,c){if(c==null)a[b]=a
else a[b]=c},
ey(){var t=Object.create(null)
A.dn(t,"<non-identifier-key>",t)
delete t["<non-identifier-key>"]
return t},
cC(a,b,c){return b.h("@<0>").u(c).h("d7<1,2>").a(A.ft(a,new A.a0(b.h("@<0>").u(c).h("a0<1,2>"))))},
el(a,b){return new A.a0(a.h("@<0>").u(b).h("a0<1,2>"))},
d8(a){return new A.aV(a.h("aV<0>"))},
cI(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t},
da(a){var t,s
if(A.cV(a))return"{...}"
t=new A.bA("")
try{s={}
B.b.n($.C,a)
t.a+="{"
s.a=!0
a.J(0,new A.bZ(s,t))
t.a+="}"}finally{if(0>=$.C.length)return A.b($.C,-1)
$.C.pop()}s=t.a
return s.charCodeAt(0)==0?s:s},
aR:function aR(){},
aU:function aU(a){var _=this
_.a=0
_.e=_.d=_.c=_.b=null
_.$ti=a},
aS:function aS(a,b){this.a=a
this.$ti=b},
aT:function aT(a,b,c){var _=this
_.a=a
_.b=b
_.c=0
_.d=null
_.$ti=c},
aV:function aV(a){var _=this
_.a=0
_.f=_.e=_.d=_.c=_.b=null
_.r=0
_.$ti=a},
bJ:function bJ(a){this.a=a
this.b=null},
aW:function aW(a,b,c){var _=this
_.a=a
_.b=b
_.d=_.c=null
_.$ti=c},
k:function k(){},
u:function u(){},
bZ:function bZ(a,b){this.a=a
this.b=b},
ag:function ag(){},
b1:function b1(){},
fg(a,b){var t,s,r,q=null
try{q=JSON.parse(a)}catch(s){t=A.fN(s)
r=String(t)
throw A.d(new A.Z(r))}r=A.cg(q)
return r},
cg(a){var t
if(a==null)return null
if(typeof a!="object")return a
if(!Array.isArray(a))return new A.bH(a,Object.create(null))
for(t=0;t<a.length;++t)a[t]=A.cg(a[t])
return a},
bH:function bH(a,b){this.a=a
this.b=b
this.c=null},
bI:function bI(a){this.a=a},
bc:function bc(){},
be:function be(){},
bW:function bW(){},
bX:function bX(a){this.a=a},
cD(a,b,c,d){var t,s=J.ei(a,d)
if(a!==0&&b!=null)for(t=0;t<a;++t)s[t]=b
return s},
em(a,b,c){var t,s,r=A.q([],c.h("n<0>"))
for(t=a.length,s=0;s<a.length;a.length===t||(0,A.bN)(a),++s)B.b.n(r,c.a(a[s]))
r.$flags=1
return r},
d9(a,b){var t,s=A.q([],b.h("n<0>"))
for(t=a.gq(a);t.l();)B.b.n(s,t.gk())
return s},
ew(a){var t
A.c1(0,"start")
t=A.d9(a,u.S)
return A.eq(t)},
dh(a,b,c){var t=J.d0(b)
if(!t.l())return a
if(c.length===0){do a+=A.l(t.gk())
while(t.l())}else{a+=A.l(t.gk())
while(t.l())a=a+c+A.l(t.gk())}return a},
bQ(a){if(typeof a=="number"||A.ch(a)||a==null)return J.b7(a)
if(typeof a=="string")return JSON.stringify(a)
return A.de(a)},
b9(a){return new A.b8(a)},
cw(a){return new A.P(!1,null,null,a)},
es(a,b){return new A.aH(null,null,!0,a,b,"Value not in range")},
af(a,b,c,d,e){return new A.aH(b,c,!0,a,d,"Invalid value")},
et(a,b,c){if(0>a||a>c)throw A.d(A.af(a,0,c,"start",null))
if(b!=null){if(a>b||b>c)throw A.d(A.af(b,a,c,"end",null))
return b}return c},
c1(a,b){if(a<0)throw A.d(A.af(a,0,null,b,null))
return a},
cy(a,b,c,d){return new A.bf(b,!0,a,d,"Index out of range")},
cH(a){return new A.aO(a)},
dk(a){return new A.bD(a)},
ev(a){return new A.aK(a)},
Q(a){return new A.bd(a)},
eh(a,b,c){var t,s
if(A.cV(a)){if(b==="("&&c===")")return"(...)"
return b+"..."+c}t=A.q([],u.s)
B.b.n($.C,a)
try{A.ff(a,t)}finally{if(0>=$.C.length)return A.b($.C,-1)
$.C.pop()}s=A.dh(b,u.R.a(t),", ")+c
return s.charCodeAt(0)==0?s:s},
cz(a,b,c){var t,s
if(A.cV(a))return b+"..."+c
t=new A.bA(b)
B.b.n($.C,a)
try{s=t
s.a=A.dh(s.a,a,", ")}finally{if(0>=$.C.length)return A.b($.C,-1)
$.C.pop()}t.a+=c
s=t.a
return s.charCodeAt(0)==0?s:s},
ff(a,b){var t,s,r,q,p,o,n,m=a.gq(a),l=0,k=0
for(;;){if(!(l<80||k<3))break
if(!m.l())return
t=A.l(m.gk())
B.b.n(b,t)
l+=t.length+2;++k}if(!m.l()){if(k<=5)return
if(0>=b.length)return A.b(b,-1)
s=b.pop()
if(0>=b.length)return A.b(b,-1)
r=b.pop()}else{q=m.gk();++k
if(!m.l()){if(k<=4){B.b.n(b,A.l(q))
return}s=A.l(q)
if(0>=b.length)return A.b(b,-1)
r=b.pop()
l+=s.length+2}else{p=m.gk();++k
for(;m.l();q=p,p=o){o=m.gk();++k
if(k>100){for(;;){if(!(l>75&&k>3))break
if(0>=b.length)return A.b(b,-1)
l-=b.pop().length+2;--k}B.b.n(b,"...")
return}}r=A.l(q)
s=A.l(p)
l+=s.length+r.length+4}}if(k>b.length+2){l+=5
n="..."}else n=null
for(;;){if(!(l>80&&b.length>3))break
if(0>=b.length)return A.b(b,-1)
l-=b.pop().length+2
if(n==null){l+=5
n="..."}}if(n!=null)B.b.n(b,n)
B.b.n(b,r)
B.b.n(b,s)},
db(a,b,c,d){var t
if(B.d===c)return A.di(J.z(a),J.z(b),$.cv())
if(B.d===d){t=J.z(a)
b=J.z(b)
c=J.z(c)
return A.cG(A.T(A.T(A.T($.cv(),t),b),c))}t=J.z(a)
b=J.z(b)
c=J.z(c)
d=J.z(d)
d=A.cG(A.T(A.T(A.T(A.T($.cv(),t),b),c),d))
return d},
m:function m(){},
b8:function b8(a){this.a=a},
aM:function aM(){},
P:function P(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
aH:function aH(a,b,c,d,e,f){var _=this
_.e=a
_.f=b
_.a=c
_.b=d
_.c=e
_.d=f},
bf:function bf(a,b,c,d,e){var _=this
_.f=a
_.a=b
_.b=c
_.c=d
_.d=e},
aO:function aO(a){this.a=a},
bD:function bD(a){this.a=a},
aK:function aK(a){this.a=a},
bd:function bd(a){this.a=a},
aJ:function aJ(){},
Z:function Z(a){this.a=a},
c:function c(){},
aF:function aF(){},
h:function h(){},
bA:function bA(a){this.a=a},
eW(a,b,c,d,e,f,g){u.Z.a(a)
A.aj(g)
if(g>=5)return a.$5(b,c,d,e,f)
if(g===4)return a.$4(b,c,d,e)
if(g===3)return a.$3(b,c,d)
if(g===2)return a.$2(b,c)
if(g===1)return a.$1(b)
return a.$0()},
dK(a){return a==null||A.ch(a)||typeof a=="number"||typeof a=="string"||u.U.b(a)||u.E.b(a)||u.h.b(a)||u.W.b(a)||u.D.b(a)||u.k.b(a)||u.v.b(a)||u.B.b(a)||u.q.b(a)||u.J.b(a)||u.Y.b(a)},
cW(a){if(A.dK(a))return a
return new A.cq(new A.aU(u.A)).$1(a)},
cq:function cq(a){this.a=a},
dS(a,b,c){A.dN(c,u.H,"T","min")
return Math.min(c.a(a),c.a(b))},
dR(a,b,c){A.dN(c,u.H,"T","max")
return Math.max(c.a(a),c.a(b))},
a4:function a4(a,b,c){this.a=a
this.b=b
this.$ti=c},
bP:function bP(a){this.a=a},
fs(a){var t,s,r
if(a.a!==576||a.b!==576)throw A.d(A.cw("Rectify the board before segmentation."))
t=a.X(11,7)
s=A.q([],u.e)
for(r=0;r<81;++r)s.push(A.eX(a,t,B.a.C(r,9)*64,B.a.F(r,9)*64))
return s},
eX(a,b,c,d){var t,s,r={},q=new Uint8Array(2304)
for(t=0;t<48;t=s){s=t+1
B.i.ab(q,t*48,s*48,b,(d+t+8)*576+c+8)}r.a=0
r.b=null
A.dO(q,48,new A.cf(r,d,c,a))
return r.b},
cf:function cf(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
en(a,b,c){var t,s,r,q,p,o,n,m
if(a<90||b<90||a*b>26e5||c.length!==4*a*b)throw A.d(B.v)
t=a*b
s=new Uint8Array(t)
for(r=c.length,q=0;q<t;++q){p=4*q
if(!(p<r))return A.b(c,p)
o=c[p]
n=p+1
if(!(n<r))return A.b(c,n)
n=c[n]
m=p+2
if(!(m<r))return A.b(c,m)
m=B.c.N((o*54+n*183+c[m]*18)/255)
if(!(q<t))return A.b(s,q)
s[q]=m}return new A.bm(a,b,s)},
df(a0){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b=new A.c0(),a=a0.length
if(0>=a)return A.b(a0,0)
t=a0[0]
if(1>=a)return A.b(a0,1)
s=a0[1]
if(2>=a)return A.b(a0,2)
r=a0[2]
if(3>=a)return A.b(a0,3)
q=a0[3]
a=s.a
p=r.a
o=a-p
n=q.a
m=n-p
l=s.b
k=r.b
j=l-k
i=q.b
h=i-k
g=t.a
f=g-a+p-n
p=t.b
e=p-l+k-i
d=o*h-m*j
if(Math.abs(d)<0.000001)A.aq(B.x)
k=(f*h-m*e)/d
b.a=k
c=(o*e-f*j)/d
b.b=c
b.c=g
b.d=p
k=1+k
b.e=a*k-g
c=1+c
b.f=n*c-g
b.r=l*k-p
b.w=i*c-p
return b},
dO(a,b,a0){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=a.length,c=new Int32Array(d)
for(t=B.a.H(d,b)-1,s=b-1,r=0;r<d;++r){if(a[r]===0)continue
a.$flags&2&&A.b6(a)
a[r]=0
if(0>=d)return A.b(c,0)
c[0]=r
for(q=1,p=0;p<q;++p){if(!(p<d))return A.b(c,p)
o=c[p]
n=B.a.C(o,b)
m=B.a.H(o,b)
l=Math.max(n-1,0)
k=Math.min(n+1,s)
for(j=Math.max(m-1,0),i=Math.min(m+1,t);j<=i;++j)for(h=j*b,g=l;g<=k;++g){f=h+g
if(!(f>=0&&f<d))return A.b(a,f)
if(a[f]!==0){a[f]=0
e=q+1
if(!(q>=0&&q<d))return A.b(c,q)
c[q]=f
q=e}}}a0.$2(c,q)}},
fD(a){var t,s,r={},q=a.a,p=a.b,o=Math.min(q,p),n=B.a.L(B.c.N(o/35),6,36)
r.a=null
t=r.b=0
for(s=[12,6,22];t<3;++t){A.dO(a.X(n,s[t]),q,new A.cr(r,o,q,p,a))
if(r.b>12.5)break}return r.a},
cY(a){var t,s,r,q,p,o,n,m,l,k
if(a.length!==4)return!1
for(t=0;t<4;t=q){s=a.length
if(!(t<s))return A.b(a,t)
r=a[t]
q=t+1
p=q%4
if(!(p<s))return A.b(a,p)
o=a[p]
p=(t+2)%4
if(!(p<s))return A.b(a,p)
n=a[p]
p=o.$ti
p.a(r)
s=o.a
p=p.c
m=p.a(s-r.a)
l=o.b
p=p.a(l-r.b)
k=n.$ti
k.a(o)
k=k.c
s=k.a(n.a-s)
if(m*k.a(n.b-l)-p*s<=1||r.a7(o)<36)return!1}return!0},
bm:function bm(a,b,c){this.a=a
this.b=b
this.c=c},
c0:function c0(){var _=this
_.w=_.r=_.f=_.e=_.d=_.c=_.b=_.a=$},
cr:function cr(a,b,c,d,e){var _=this
_.a=a
_.b=b
_.c=c
_.d=d
_.e=e},
fp(a){var t,s,r,q,p,o,n=u.S,m=A.el(n,n),l=A.d8(n)
for(t=0;t<81;++t){s=a[t]
if(s===0)continue
for(n=B.a.F(t,9),r=B.a.C(t,9),r=[n,9+r,18+B.a.F(t,27)*3+B.a.F(r,3)],q=0;q<3;++q){p=r[q]*10+s
o=m.m(0,p)
if(o!=null){l.n(0,o)
l.n(0,t)}m.v(0,p,t)}}return l},
fK(a0,a1,a2){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a
if(!A.cY(a1))throw A.d(B.u)
t=[0,1,2,3]
s=u.S
r=u.O
q=null
p=0
for(;p<4;++p){o=t[p]
n=A.q([],r)
for(m=0;m<4;++m){l=B.a.C(m+o,4)
if(!(l<a1.length))return A.b(a1,l)
n.push(a1[l])}k=A.df(n).aa(a0,576)
j=A.fs(k)
i=A.cD(81,0,!1,s)
h=A.d8(s)
for(g=0,f=0,m=0;m<81;++m){if(!(m<j.length))return A.b(j,m)
e=j[m]
if(e==null)continue
d=a2.aq(e)
c=d.a
if(c<0.87||d.b===0)h.n(0,m)
n=d.b
B.b.v(i,m,n)
if(n>0){g+=c;++f}}b=A.fp(i)
if(f===0)a=0
else{n=b.a
l=f<17?17:f
a=(g-0.6*n)/l}if(q==null||a>q.d)q=new A.c2(i,h,k,a)
if(a>0.965&&f>=17)break}q.toString
return q},
c2:function c2(a,b,c,d){var _=this
_.a=a
_.b=b
_.c=c
_.d=d},
c3:function c3(){},
fF(){var t,s=v.G.globalThis,r=new A.cs()
if(typeof r=="function")A.aq(A.cw("Attempting to rewrap a JS function."))
t=function(a,b){return function(c,d,e,f,g){return a(b,c,d,e,f,g,arguments.length)}}(A.eW,r)
t[$.cZ()]=r
s.stillScan=t},
cs:function cs(){},
fL(a){throw A.r(new A.ay("Field '"+a+"' has been assigned during initialization."),new Error())},
ab(){throw A.r(A.ek(""),new Error())}},B={}
var w=[A,J,B]
var $={}
A.cA.prototype={}
J.bh.prototype={
B(a,b){return a===b},
gp(a){return A.bw(a)},
i(a){return"Instance of '"+A.bx(a)+"'"},
gt(a){return A.N(A.cN(this))}}
J.bj.prototype={
i(a){return String(a)},
gp(a){return a?519018:218159},
gt(a){return A.N(u.y)},
$ii:1,
$iao:1}
J.au.prototype={
B(a,b){return null==b},
i(a){return"null"},
gp(a){return 0},
$ii:1}
J.ax.prototype={$io:1}
J.S.prototype={
gp(a){return 0},
i(a){return String(a)}}
J.bv.prototype={}
J.aN.prototype={}
J.I.prototype={
i(a){var t=a[$.cZ()]
if(t==null)return this.ac(a)
return"JavaScript function for "+J.b7(t)},
$iR:1}
J.ad.prototype={
gp(a){return 0},
i(a){return String(a)}}
J.ae.prototype={
gp(a){return 0},
i(a){return String(a)}}
J.n.prototype={
n(a,b){A.M(a).c.a(b)
a.$flags&1&&A.b6(a,29)
a.push(b)},
ao(a,b){var t
A.M(a).h("c<1>").a(b)
a.$flags&1&&A.b6(a,"addAll",2)
for(t=b.gq(b);t.l();)a.push(t.gk())},
G(a,b,c){var t=A.M(a)
return new A.K(a,t.u(c).h("1(2)").a(b),t.h("@<1>").u(c).h("K<1,2>"))},
az(a,b){var t,s=A.cD(a.length,"",!1,u.N)
for(t=0;t<a.length;++t)this.v(s,t,A.l(a[t]))
return s.join(b)},
a9(a,b){var t,s,r
A.M(a).h("1(1,1)").a(b)
t=a.length
if(t===0)throw A.d(A.eg())
if(0>=t)return A.b(a,0)
s=a[0]
for(r=1;r<t;++r){s=b.$2(s,a[r])
if(t!==a.length)throw A.d(A.Q(a))}return s},
D(a,b){if(!(b>=0&&b<a.length))return A.b(a,b)
return a[b]},
i(a){return A.cz(a,"[","]")},
gq(a){return new J.X(a,a.length,A.M(a).h("X<1>"))},
gp(a){return A.bw(a)},
gj(a){return a.length},
m(a,b){if(!(b>=0&&b<a.length))throw A.d(A.bM(a,b))
return a[b]},
v(a,b,c){A.M(a).c.a(c)
a.$flags&2&&A.b6(a)
if(!(b>=0&&b<a.length))throw A.d(A.bM(a,b))
a[b]=c},
$ie:1,
$ic:1,
$ij:1}
J.bi.prototype={
aB(a){var t,s,r
if(!Array.isArray(a))return null
t=a.$flags|0
if((t&4)!==0)s="const, "
else if((t&2)!==0)s="unmodifiable, "
else s=(t&1)!==0?"fixed, ":""
r="Instance of '"+A.bx(a)+"'"
if(s==="")return r
return r+" ("+s+"length: "+a.length+")"}}
J.bV.prototype={}
J.X.prototype={
gk(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t,s=this,r=s.a,q=r.length
if(s.b!==q){r=A.bN(r)
throw A.d(r)}t=s.c
if(t>=q){s.d=null
return!1}s.d=r[t]
s.c=t+1
return!0},
$iD:1}
J.av.prototype={
U(a,b){var t
if(a<b)return-1
else if(a>b)return 1
else if(a===b){if(a===0){t=this.gW(b)
if(this.gW(a)===t)return 0
if(this.gW(a))return-1
return 1}return 0}else if(isNaN(a)){if(isNaN(b))return 0
return 1}else return-1},
gW(a){return a===0?1/a<0:a<0},
M(a){var t,s
if(a>=0){if(a<=2147483647)return a|0}else if(a>=-2147483648){t=a|0
return a===t?t:t-1}s=Math.floor(a)
if(isFinite(s))return s
throw A.d(A.cH(""+a+".floor()"))},
N(a){if(a>0){if(a!==1/0)return Math.round(a)}else if(a>-1/0)return 0-Math.round(0-a)
throw A.d(A.cH(""+a+".round()"))},
L(a,b,c){if(B.a.U(b,c)>0)throw A.d(A.bL(b))
if(this.U(a,b)<0)return b
if(this.U(a,c)>0)return c
return a},
i(a){if(a===0&&1/a<0)return"-0.0"
else return""+a},
gp(a){var t,s,r,q,p=a|0
if(a===p)return p&536870911
t=Math.abs(a)
s=Math.log(t)/0.6931471805599453|0
r=Math.pow(2,s)
q=t<1?t/r:r/t
return((q*9007199254740992|0)+(q*3542243181176521|0))*599197+s*1259&536870911},
C(a,b){var t=a%b
if(t===0)return 0
if(t>0)return t
if(b<0)return t-b
else return t+b},
H(a,b){if((a|0)===a)if(b>=1||b<-1)return a/b|0
return this.a4(a,b)},
F(a,b){return(a|0)===a?a/b|0:this.a4(a,b)},
a4(a,b){var t=a/b
if(t>=-2147483648&&t<=2147483647)return t|0
if(t>0){if(t!==1/0)return Math.floor(t)}else if(t>-1/0)return Math.ceil(t)
throw A.d(A.cH("Result of truncating division is "+A.l(t)+": "+A.l(a)+" ~/ "+b))},
a3(a,b){var t
if(a>0)t=this.am(a,b)
else{t=b>31?31:b
t=a>>t>>>0}return t},
am(a,b){return b>31?0:a>>>b},
gt(a){return A.N(u.H)},
$if:1,
$iO:1}
J.at.prototype={
gt(a){return A.N(u.S)},
$ii:1,
$ia:1}
J.bk.prototype={
gt(a){return A.N(u.i)},
$ii:1}
J.aw.prototype={
i(a){return a},
gp(a){var t,s,r
for(t=a.length,s=0,r=0;r<t;++r){s=s+a.charCodeAt(r)&536870911
s=s+((s&524287)<<10)&536870911
s^=s>>6}s=s+((s&67108863)<<3)&536870911
s^=s>>11
return s+((s&16383)<<15)&536870911},
gt(a){return A.N(u.N)},
gj(a){return a.length},
m(a,b){if(b>=a.length)throw A.d(A.bM(a,b))
return a[b]},
$ii:1,
$it:1}
A.ay.prototype={
i(a){return"LateInitializationError: "+this.a}}
A.c4.prototype={}
A.e.prototype={}
A.B.prototype={
gq(a){var t=this
return new A.a2(t,t.gj(t),A.al(t).h("a2<B.E>"))},
G(a,b,c){var t=A.al(this)
return new A.K(this,t.u(c).h("1(B.E)").a(b),t.h("@<B.E>").u(c).h("K<1,2>"))}}
A.aL.prototype={
gah(){var t=J.ar(this.a),s=this.c
if(s==null||s>t)return t
return s},
gan(){var t=J.ar(this.a),s=this.b
if(s>t)return t
return s},
gj(a){var t,s=J.ar(this.a),r=this.b
if(r>=s)return 0
t=this.c
if(t==null||t>=s)return s-r
return t-r},
D(a,b){var t=this,s=t.gan()+b
if(b<0||s>=t.gah())throw A.d(A.cy(b,t.gj(0),t,"index"))
return J.d_(t.a,s)}}
A.a2.prototype={
gk(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t,s=this,r=s.a,q=J.cR(r),p=q.gj(r)
if(s.b!==p)throw A.d(A.Q(r))
t=s.c
if(t>=p){s.d=null
return!1}s.d=q.D(r,t);++s.c
return!0},
$iD:1}
A.J.prototype={
gq(a){var t=this.a
return new A.aA(t.gq(t),this.b,A.al(this).h("aA<1,2>"))},
gj(a){var t=this.a
return t.gj(t)}}
A.Y.prototype={$ie:1}
A.aA.prototype={
l(){var t=this,s=t.b
if(s.l()){t.a=t.c.$1(s.gk())
return!0}t.a=null
return!1},
gk(){var t=this.a
return t==null?this.$ti.y[1].a(t):t},
$iD:1}
A.K.prototype={
gj(a){return J.ar(this.a)},
D(a,b){return this.b.$1(J.d_(this.a,b))}}
A.aP.prototype={
gq(a){return new A.aQ(J.d0(this.a),this.b,this.$ti.h("aQ<1>"))},
G(a,b,c){var t=this.$ti
return new A.J(this,t.u(c).h("1(2)").a(b),t.h("@<1>").u(c).h("J<1,2>"))}}
A.aQ.prototype={
l(){var t,s
for(t=this.a,s=this.b;t.l();)if(s.$1(t.gk()))return!0
return!1},
gk(){return this.a.gk()},
$iD:1}
A.w.prototype={}
A.b0.prototype={$r:"+confidence,digit(1,2)",$s:1}
A.bg.prototype={
B(a,b){if(b==null)return!1
return b instanceof A.a_&&this.a.B(0,b.a)&&A.cT(this)===A.cT(b)},
gp(a){return A.db(this.a,A.cT(this),B.d,B.d)},
i(a){var t=B.b.az([A.N(this.$ti.c)],", ")
return this.a.i(0)+" with "+("<"+t+">")}}
A.a_.prototype={
$2(a,b){return this.a.$1$2(a,b,this.$ti.y[0])},
$S(){return A.fC(A.cj(this.a),this.$ti)}}
A.aI.prototype={}
A.c5.prototype={
A(a){var t,s,r=this,q=new RegExp(r.a).exec(a)
if(q==null)return null
t=Object.create(null)
s=r.b
if(s!==-1)t.arguments=q[s+1]
s=r.c
if(s!==-1)t.argumentsExpr=q[s+1]
s=r.d
if(s!==-1)t.expr=q[s+1]
s=r.e
if(s!==-1)t.method=q[s+1]
s=r.f
if(s!==-1)t.receiver=q[s+1]
return t}}
A.aG.prototype={
i(a){return"Null check operator used on a null value"}}
A.bl.prototype={
i(a){var t,s=this,r="NoSuchMethodError: method not found: '",q=s.b
if(q==null)return"NoSuchMethodError: "+s.a
t=s.c
if(t==null)return r+q+"' ("+s.a+")"
return r+q+"' on '"+t+"' ("+s.a+")"}}
A.bE.prototype={
i(a){var t=this.a
return t.length===0?"Error":"Error: "+t}}
A.c_.prototype={
i(a){return"Throw of null ('"+(this.a===null?"null":"undefined")+"' from JavaScript)"}}
A.y.prototype={
i(a){var t=this.constructor,s=t==null?null:t.name
return"Closure '"+A.dV(s==null?"unknown":s)+"'"},
$iR:1,
gaC(){return this},
$C:"$1",
$R:1,
$D:null}
A.bb.prototype={$C:"$2",$R:2}
A.bB.prototype={}
A.bz.prototype={
i(a){var t=this.$static_name
if(t==null)return"Closure of unknown static method"
return"Closure '"+A.dV(t)+"'"}}
A.ac.prototype={
B(a,b){if(b==null)return!1
if(this===b)return!0
if(!(b instanceof A.ac))return!1
return this.$_target===b.$_target&&this.a===b.a},
gp(a){return(A.cu(this.a)^A.bw(this.$_target))>>>0},
i(a){return"Closure '"+this.$_name+"' of "+("Instance of '"+A.bx(this.a)+"'")}}
A.by.prototype={
i(a){return"RuntimeError: "+this.a}}
A.a0.prototype={
gj(a){return this.a},
gE(){return new A.a1(this,this.$ti.h("a1<1>"))},
m(a,b){var t,s,r,q,p=null
if(typeof b=="string"){t=this.b
if(t==null)return p
s=t[b]
r=s==null?p:s.b
return r}else if(typeof b=="number"&&(b&0x3fffffff)===b){q=this.c
if(q==null)return p
s=q[b]
r=s==null?p:s.b
return r}else return this.aw(b)},
aw(a){var t,s,r=this.d
if(r==null)return null
t=r[J.z(a)&1073741823]
s=this.a8(t,a)
if(s<0)return null
return t[s].b},
v(a,b,c){var t,s,r,q,p,o,n=this,m=n.$ti
m.c.a(b)
m.y[1].a(c)
if(typeof b=="string"){t=n.b
n.Y(t==null?n.b=n.S():t,b,c)}else if(typeof b=="number"&&(b&0x3fffffff)===b){s=n.c
n.Y(s==null?n.c=n.S():s,b,c)}else{r=n.d
if(r==null)r=n.d=n.S()
q=J.z(b)&1073741823
p=r[q]
if(p==null)r[q]=[n.T(b,c)]
else{o=n.a8(p,b)
if(o>=0)p[o].b=c
else p.push(n.T(b,c))}}},
J(a,b){var t,s,r=this
r.$ti.h("~(1,2)").a(b)
t=r.e
s=r.r
while(t!=null){b.$2(t.a,t.b)
if(s!==r.r)throw A.d(A.Q(r))
t=t.c}},
Y(a,b,c){var t,s=this.$ti
s.c.a(b)
s.y[1].a(c)
t=a[b]
if(t==null)a[b]=this.T(b,c)
else t.b=c},
T(a,b){var t=this,s=t.$ti,r=new A.bY(s.c.a(a),s.y[1].a(b))
if(t.e==null)t.e=t.f=r
else t.f=t.f.c=r;++t.a
t.r=t.r+1&1073741823
return r},
a8(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.bO(a[s].a,b))return s
return-1},
i(a){return A.da(this)},
S(){var t=Object.create(null)
t["<non-identifier-key>"]=t
delete t["<non-identifier-key>"]
return t},
$id7:1}
A.bY.prototype={}
A.a1.prototype={
gj(a){return this.a.a},
gq(a){var t=this.a
return new A.az(t,t.r,t.e,this.$ti.h("az<1>"))}}
A.az.prototype={
gk(){return this.d},
l(){var t,s=this,r=s.a
if(s.b!==r.r)throw A.d(A.Q(r))
t=s.c
if(t==null){s.d=null
return!1}else{s.d=t.a
s.c=t.c
return!0}},
$iD:1}
A.cm.prototype={
$1(a){return this.a(a)},
$S:2}
A.cn.prototype={
$2(a,b){return this.a(a,b)},
$S:3}
A.co.prototype={
$1(a){return this.a(A.ak(a))},
$S:4}
A.a6.prototype={
i(a){return this.a5(!1)},
a5(a){var t,s,r,q,p,o=this.ai(),n=this.a2(),m=(a?"Record ":"")+"("
for(t=o.length,s="",r=0;r<t;++r,s=", "){m+=s
q=o[r]
if(typeof q=="string")m=m+q+": "
if(!(r<n.length))return A.b(n,r)
p=n[r]
m=a?m+A.de(p):m+A.l(p)}m+=")"
return m.charCodeAt(0)==0?m:m},
ai(){var t,s=this.$s
while($.cb.length<=s)B.b.n($.cb,null)
t=$.cb[s]
if(t==null){t=this.af()
B.b.v($.cb,s,t)}return t},
af(){var t,s,r,q=this.$r,p=q.indexOf("("),o=q.substring(1,p),n=q.substring(p),m=n==="()"?0:n.replace(/[^,]/g,"").length+1,l=A.q(new Array(m),u.f)
for(t=0;t<m;++t)l[t]=t
if(o!==""){s=o.split(",")
t=s.length
for(r=m;t>0;){--r;--t
B.b.v(l,r,s[t])}}l=A.em(l,!1,u.K)
l.$flags=3
return l}}
A.ah.prototype={
a2(){return[this.a,this.b]},
B(a,b){if(b==null)return!1
return b instanceof A.ah&&this.$s===b.$s&&J.bO(this.a,b.a)&&J.bO(this.b,b.b)},
gp(a){return A.db(this.$s,this.a,this.b,B.d)}}
A.a3.prototype={
gt(a){return B.C},
a6(a,b,c){var t=new DataView(a,b,c)
return t},
$ii:1,
$ia3:1,
$iba:1}
A.aD.prototype={
gap(a){if(((a.$flags|0)&2)!==0)return new A.bK(a.buffer)
else return a.buffer},
ak(a,b,c,d){var t=A.af(b,0,c,d,null)
throw A.d(t)},
Z(a,b,c,d){if(b>>>0!==b||b>c)this.ak(a,b,c,d)}}
A.bK.prototype={
a6(a,b,c){var t=A.ep(this.a,b,c)
t.$flags=3
return t},
$iba:1}
A.bn.prototype={
gt(a){return B.D},
$ii:1,
$icx:1}
A.v.prototype={
gj(a){return a.length},
$iA:1}
A.aB.prototype={
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ie:1,
$ic:1,
$ij:1}
A.aC.prototype={
ab(a,b,c,d,e){var t,s,r,q
u._.a(d)
a.$flags&2&&A.b6(a,5)
t=a.length
this.Z(a,b,t,"start")
this.Z(a,c,t,"end")
if(b>c)A.aq(A.af(b,0,c,null,null))
s=c-b
r=d.length
if(r-e<s)A.aq(A.ev("Not enough elements"))
q=e!==0||r!==s?d.subarray(e,e+s):d
a.set(q,b)
return},
$ie:1,
$ic:1,
$ij:1}
A.bo.prototype={
gt(a){return B.E},
$ii:1,
$ibR:1}
A.bp.prototype={
gt(a){return B.F},
$ii:1,
$ibS:1}
A.bq.prototype={
gt(a){return B.G},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ibT:1}
A.br.prototype={
gt(a){return B.H},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ias:1}
A.bs.prototype={
gt(a){return B.I},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ibU:1}
A.bt.prototype={
gt(a){return B.K},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ic7:1}
A.bu.prototype={
gt(a){return B.L},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ic8:1}
A.aE.prototype={
gt(a){return B.M},
gj(a){return a.length},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$ic9:1}
A.F.prototype={
gt(a){return B.N},
gj(a){return a.length},
m(a,b){A.a7(b,a,a.length)
return a[b]},
$ii:1,
$iF:1,
$ibC:1}
A.aX.prototype={}
A.aY.prototype={}
A.aZ.prototype={}
A.b_.prototype={}
A.G.prototype={
h(a){return A.b5(v.typeUniverse,this,a)},
u(a){return A.dy(v.typeUniverse,this,a)}}
A.bG.prototype={}
A.cc.prototype={
i(a){return A.x(this.a,null)}}
A.bF.prototype={
i(a){return this.a}}
A.ai.prototype={}
A.aR.prototype={
gj(a){return this.a},
gE(){return new A.aS(this,this.$ti.h("aS<1>"))},
ar(a){var t,s
if(typeof a=="string"&&a!=="__proto__"){t=this.b
return t==null?!1:t[a]!=null}else if(typeof a=="number"&&(a&1073741823)===a){s=this.c
return s==null?!1:s[a]!=null}else return this.ag(a)},
ag(a){var t=this.d
if(t==null)return!1
return this.I(this.a1(t,a),a)>=0},
m(a,b){var t,s,r
if(typeof b=="string"&&b!=="__proto__"){t=this.b
s=t==null?null:A.dm(t,b)
return s}else if(typeof b=="number"&&(b&1073741823)===b){r=this.c
s=r==null?null:A.dm(r,b)
return s}else return this.aj(b)},
aj(a){var t,s,r=this.d
if(r==null)return null
t=this.a1(r,a)
s=this.I(t,a)
return s<0?null:t[s+1]},
v(a,b,c){var t,s,r,q,p=this,o=p.$ti
o.c.a(b)
o.y[1].a(c)
t=p.d
if(t==null)t=p.d=A.ey()
s=A.cu(b)&1073741823
r=t[s]
if(r==null){A.dn(t,s,[b,c]);++p.a
p.e=null}else{q=p.I(r,b)
if(q>=0)r[q+1]=c
else{r.push(b,c);++p.a
p.e=null}}},
J(a,b){var t,s,r,q,p,o,n=this,m=n.$ti
m.h("~(1,2)").a(b)
t=n.a0()
for(s=t.length,r=m.c,m=m.y[1],q=0;q<s;++q){p=t[q]
r.a(p)
o=n.m(0,p)
b.$2(p,o==null?m.a(o):o)
if(t!==n.e)throw A.d(A.Q(n))}},
a0(){var t,s,r,q,p,o,n,m,l,k,j=this,i=j.e
if(i!=null)return i
i=A.cD(j.a,null,!1,u.z)
t=j.b
s=0
if(t!=null){r=Object.getOwnPropertyNames(t)
q=r.length
for(p=0;p<q;++p){i[s]=r[p];++s}}o=j.c
if(o!=null){r=Object.getOwnPropertyNames(o)
q=r.length
for(p=0;p<q;++p){i[s]=+r[p];++s}}n=j.d
if(n!=null){r=Object.getOwnPropertyNames(n)
q=r.length
for(p=0;p<q;++p){m=n[r[p]]
l=m.length
for(k=0;k<l;k+=2){i[s]=m[k];++s}}}return j.e=i},
a1(a,b){return a[A.cu(b)&1073741823]}}
A.aU.prototype={
I(a,b){var t,s,r
if(a==null)return-1
t=a.length
for(s=0;s<t;s+=2){r=a[s]
if(r==null?b==null:r===b)return s}return-1}}
A.aS.prototype={
gj(a){return this.a.a},
gq(a){var t=this.a
return new A.aT(t,t.a0(),this.$ti.h("aT<1>"))}}
A.aT.prototype={
gk(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t=this,s=t.b,r=t.c,q=t.a
if(s!==q.e)throw A.d(A.Q(q))
else if(r>=s.length){t.d=null
return!1}else{t.d=s[r]
t.c=r+1
return!0}},
$iD:1}
A.aV.prototype={
gq(a){var t=this,s=new A.aW(t,t.r,t.$ti.h("aW<1>"))
s.c=t.e
return s},
gj(a){return this.a},
n(a,b){var t,s,r=this
r.$ti.c.a(b)
if(typeof b=="string"&&b!=="__proto__"){t=r.b
return r.a_(t==null?r.b=A.cI():t,b)}else if(typeof b=="number"&&(b&1073741823)===b){s=r.c
return r.a_(s==null?r.c=A.cI():s,b)}else return r.ae(b)},
ae(a){var t,s,r,q=this
q.$ti.c.a(a)
t=q.d
if(t==null)t=q.d=A.cI()
s=J.z(a)&1073741823
r=t[s]
if(r==null)t[s]=[q.O(a)]
else{if(q.I(r,a)>=0)return!1
r.push(q.O(a))}return!0},
a_(a,b){this.$ti.c.a(b)
if(u.d.a(a[b])!=null)return!1
a[b]=this.O(b)
return!0},
O(a){var t=this,s=new A.bJ(t.$ti.c.a(a))
if(t.e==null)t.e=t.f=s
else t.f=t.f.b=s;++t.a
t.r=t.r+1&1073741823
return s},
I(a,b){var t,s
if(a==null)return-1
t=a.length
for(s=0;s<t;++s)if(J.bO(a[s].a,b))return s
return-1}}
A.bJ.prototype={}
A.aW.prototype={
gk(){var t=this.d
return t==null?this.$ti.c.a(t):t},
l(){var t=this,s=t.c,r=t.a
if(t.b!==r.r)throw A.d(A.Q(r))
else if(s==null){t.d=null
return!1}else{t.d=t.$ti.h("1?").a(s.a)
t.c=s.b
return!0}},
$iD:1}
A.k.prototype={
gq(a){return new A.a2(a,a.length,A.W(a).h("a2<k.E>"))},
D(a,b){if(!(b>=0&&b<a.length))return A.b(a,b)
return a[b]},
G(a,b,c){var t=A.W(a)
return new A.K(a,t.u(c).h("1(k.E)").a(b),t.h("@<k.E>").u(c).h("K<1,2>"))},
i(a){return A.cz(a,"[","]")}}
A.u.prototype={
J(a,b){var t,s,r,q=A.al(this)
q.h("~(u.K,u.V)").a(b)
for(t=this.gE(),t=t.gq(t),q=q.h("u.V");t.l();){s=t.gk()
r=this.m(0,s)
b.$2(s,r==null?q.a(r):r)}},
gj(a){var t=this.gE()
return t.gj(t)},
i(a){return A.da(this)}}
A.bZ.prototype={
$2(a,b){var t,s=this.a
if(!s.a)this.b.a+=", "
s.a=!1
s=this.b
t=A.l(a)
s.a=(s.a+=t)+": "
t=A.l(b)
s.a+=t},
$S:5}
A.ag.prototype={
G(a,b,c){var t=this.$ti
return new A.Y(this,t.u(c).h("1(2)").a(b),t.h("@<1>").u(c).h("Y<1,2>"))},
i(a){return A.cz(this,"{","}")},
$ie:1,
$ic:1,
$icF:1}
A.b1.prototype={}
A.bH.prototype={
m(a,b){var t,s=this.b
if(s==null)return this.c.m(0,b)
else if(typeof b!="string")return null
else{t=s[b]
return typeof t=="undefined"?this.al(b):t}},
gj(a){return this.b==null?this.c.a:this.K().length},
gE(){if(this.b==null){var t=this.c
return new A.a1(t,t.$ti.h("a1<1>"))}return new A.bI(this)},
J(a,b){var t,s,r,q,p=this
u.cQ.a(b)
if(p.b==null)return p.c.J(0,b)
t=p.K()
for(s=0;s<t.length;++s){r=t[s]
q=p.b[r]
if(typeof q=="undefined"){q=A.cg(p.a[r])
p.b[r]=q}b.$2(r,q)
if(t!==p.c)throw A.d(A.Q(p))}},
K(){var t=u.M.a(this.c)
if(t==null)t=this.c=A.q(Object.keys(this.a),u.s)
return t},
al(a){var t
if(!Object.prototype.hasOwnProperty.call(this.a,a))return null
t=A.cg(this.a[a])
return this.b[a]=t}}
A.bI.prototype={
gj(a){return this.a.gj(0)},
D(a,b){var t=this.a
if(t.b==null)t=t.gE().D(0,b)
else{t=t.K()
if(!(b>=0&&b<t.length))return A.b(t,b)
t=t[b]}return t},
gq(a){var t=this.a
if(t.b==null){t=t.gE()
t=t.gq(t)}else{t=t.K()
t=new J.X(t,t.length,A.M(t).h("X<1>"))}return t}}
A.bc.prototype={}
A.be.prototype={}
A.bW.prototype={
au(a,b){var t=A.fg(a,this.gav().a)
return t},
gav(){return B.B}}
A.bX.prototype={}
A.m.prototype={}
A.b8.prototype={
i(a){var t=this.a
if(t!=null)return"Assertion failed: "+A.bQ(t)
return"Assertion failed"}}
A.aM.prototype={}
A.P.prototype={
gR(){return"Invalid argument"+(!this.a?"(s)":"")},
gP(){return""},
i(a){var t=this,s=t.c,r=s==null?"":" ("+s+")",q=t.d,p=q==null?"":": "+A.l(q),o=t.gR()+r+p
if(!t.a)return o
return o+t.gP()+": "+A.bQ(t.gV())},
gV(){return this.b}}
A.aH.prototype={
gV(){return A.dB(this.b)},
gR(){return"RangeError"},
gP(){var t,s=this.e,r=this.f
if(s==null)t=r!=null?": Not less than or equal to "+A.l(r):""
else if(r==null)t=": Not greater than or equal to "+A.l(s)
else if(r>s)t=": Not in inclusive range "+A.l(s)+".."+A.l(r)
else t=r<s?": Valid value range is empty":": Only valid value is "+A.l(s)
return t}}
A.bf.prototype={
gV(){return A.aj(this.b)},
gR(){return"RangeError"},
gP(){if(A.aj(this.b)<0)return": index must not be negative"
var t=this.f
if(t===0)return": no indices are valid"
return": index should be less than "+t},
gj(a){return this.f}}
A.aO.prototype={
i(a){return"Unsupported operation: "+this.a}}
A.bD.prototype={
i(a){return"UnimplementedError: "+this.a}}
A.aK.prototype={
i(a){return"Bad state: "+this.a}}
A.bd.prototype={
i(a){var t=this.a
if(t==null)return"Concurrent modification during iteration."
return"Concurrent modification during iteration: "+A.bQ(t)+"."}}
A.aJ.prototype={
i(a){return"Stack Overflow"},
$im:1}
A.Z.prototype={
i(a){var t=this.a,s=""!==t?"FormatException: "+t:"FormatException"
return s}}
A.c.prototype={
G(a,b,c){var t=A.al(this)
return A.eo(this,t.u(c).h("1(c.E)").a(b),t.h("c.E"),c)},
gj(a){var t,s=this.gq(this)
for(t=0;s.l();)++t
return t},
D(a,b){var t,s
A.c1(b,"index")
t=this.gq(this)
for(s=b;t.l();){if(s===0)return t.gk();--s}throw A.d(A.cy(b,b-s,this,"index"))},
i(a){return A.eh(this,"(",")")}}
A.aF.prototype={
gp(a){return A.h.prototype.gp.call(this,0)},
i(a){return"null"}}
A.h.prototype={$ih:1,
B(a,b){return this===b},
gp(a){return A.bw(this)},
i(a){return"Instance of '"+A.bx(this)+"'"},
gt(a){return A.fw(this)},
toString(){return this.i(this)}}
A.bA.prototype={
gj(a){return this.a.length},
i(a){var t=this.a
return t.charCodeAt(0)==0?t:t}}
A.cq.prototype={
$1(a){var t,s,r,q
if(A.dK(a))return a
t=this.a
if(t.ar(a))return t.m(0,a)
if(a instanceof A.u){s={}
t.v(0,a,s)
for(t=a.gE(),t=t.gq(t);t.l();){r=t.gk()
s[r]=this.$1(a.m(0,r))}return s}else if(u.R.b(a)){q=[]
t.v(0,a,q)
B.b.ao(q,J.e8(a,this,u.z))
return q}else return a},
$S:6}
A.a4.prototype={
i(a){return"Point("+A.l(this.a)+", "+A.l(this.b)+")"},
B(a,b){if(b==null)return!1
return b instanceof A.a4&&this.a===b.a&&this.b===b.b},
gp(a){return A.di(B.c.gp(this.a),B.c.gp(this.b),0)},
a7(a){var t,s
this.$ti.a(a)
t=this.a-a.a
s=this.b-a.b
return Math.sqrt(t*t+s*s)}}
A.bP.prototype={
ad(a){var t,s,r,q,p,o,n
if(a.length!==84780||A.ew(A.ex(a,0,A.fo(4,"count",u.S),A.W(a).h("k.E")))!=="SSD1")throw A.d(B.w)
t=a.BYTES_PER_ELEMENT
s=A.et(0,null,B.a.H(a.byteLength,t))
r=J.e6(B.i.gap(a),a.byteOffset+0*t,s*t)
for(q=this.a,p=q.$flags|0,o=0;o<21194;++o){n=r.getFloat32(4+o*4,!0)
p&2&&A.b6(q)
q[o]=n}},
aq(a){var t,s,r,q,p,o,n,m,l,k,j,i,h,g=new Float64Array(64)
for(t=this.a,s=a.length,r=0;r<64;++r){for(q=r*320,p=0,o=0;o<320;++o){if(!(o<s))return A.b(a,o)
n=a[o]
m=q+o
if(!(m<21194))return A.b(t,m)
p+=n*t[m]}q=Math.max(0,p/255+t[20480+r])
if(!(r<64))return A.b(g,r)
g[r]=q}l=new Float64Array(10)
for(k=0,r=0;r<10;++r){p=t[21184+r]
for(s=20544+r*64,o=0;o<64;++o){q=g[o]
n=s+o
if(!(n<21194))return A.b(t,n)
p+=q*t[n]}if(!(r<10))return A.b(l,r)
l[r]=p
if(!(k>=0&&k<10))return A.b(l,k)
if(p>l[k])k=r}for(j=0,i=0;i<10;++i){h=l[i]
if(!(k>=0&&k<10))return A.b(l,k)
j+=Math.exp((h-l[k])/1.65)}return new A.b0(1/j,k)}}
A.cf.prototype={
$2(b3,b4){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1,b2=this
if(b4<32)return
for(t=b3.length,s=48,r=48,q=0,p=0,o=0,n=0;n<b4;++n){if(!(n<t))return A.b(b3,n)
m=b3[n]
l=B.a.C(m,48)
k=B.a.F(m,48)
s=Math.min(s,l)
q=Math.max(q,l)
r=Math.min(r,k)
p=Math.max(p,k)
if(l>=9&&l<39&&k>=9&&k<39)++o}j=q-s+1
i=p-r+1
m=!0
if(o>=20)if(i>=12)if(j>=3)if(!(j>i*1.66))if(j<=44)m=i===48&&j<9
if(m)return
h=b4+o*1.2
m=b2.a
if(h<=m.a)return
for(g=b2.d.c,f=g.length,e=b2.b,d=b2.c,k=r,c=255,b=0;k<=p;++k){a=(e+k+8)*576+d+8
for(l=s;l<=q;++l){a0=a+l
if(!(a0>=0&&a0<f))return A.b(g,a0)
a1=g[a0]
c=Math.min(c,a1)
b=Math.max(b,a1)}}if(b-c<Math.max(14,b*0.105))return
m.a=h
a2=new Float32Array(320)
a3=Math.min(16/j,20/i)
a4=(16-a3*j)*0.5
a5=(20-a3*i)*0.5
for(n=0;n<b4;++n){if(!(n<t))return A.b(b3,n)
g=b3[n]
a6=(B.a.C(g,48)-s)*a3+a4
a7=(B.a.F(g,48)-r)*a3+a5
a8=a6+a3
a9=a7+a3
k=B.c.M(a7)
for(;;){if(!(k<a9&&k<20))break
c$0:{if(k<0)break c$0
b0=Math.min(a9,k+1)-Math.max(a7,k)
l=B.c.M(a6)
g=k*16
for(;;){if(!(l<a8&&l<16))break
c$1:{if(l<0)break c$1
f=Math.min(a8,l+1)
e=Math.max(a6,l)
d=g+l
if(!(d>=0&&d<320))return A.b(a2,d)
a0=a2[d]
if(!(d<320))return A.b(a2,d)
a2[d]=a0+b0*(f-e)}++l}}++k}}t=A.q([],u.t)
for(b1=0;b1<320;++b1)t.push(B.a.L(B.c.N(a2[b1]*255),0,255))
m.b=new Uint8Array(A.dE(t))},
$S:0}
A.bm.prototype={
X(a5,a6){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c=this.a,b=c+1,a=this.b,a0=b*(a+1),a1=new Int32Array(a0),a2=this.c,a3=a2.length,a4=new Uint8Array(a3)
for(t=0;t<a;t=r)for(s=t*c,r=t+1,q=r*b,p=t*b,o=0,n=0;n<c;++n){m=s+n
if(!(m>=0&&m<a3))return A.b(a2,m)
o+=a2[m]
m=q+n+1
l=p+n+1
if(!(l>=0&&l<a0))return A.b(a1,l)
l=a1[l]
if(!(m>=0&&m<a0))return A.b(a1,m)
a1[m]=l+o}for(t=0;t<a;++t){k=Math.max(0,t-a5)
j=Math.min(a,t+a5+1)
for(s=j-k,q=j*b,p=k*b,m=t*c,n=0;n<c;++n){i=Math.max(0,n-a5)
h=Math.min(c,n+a5+1)
l=q+h
if(!(l>=0&&l<a0))return A.b(a1,l)
l=a1[l]
g=p+h
if(!(g>=0&&g<a0))return A.b(a1,g)
g=a1[g]
f=q+i
if(!(f>=0&&f<a0))return A.b(a1,f)
f=a1[f]
e=p+i
if(!(e>=0&&e<a0))return A.b(a1,e)
e=a1[e]
d=m+n
if(!(d>=0&&d<a3))return A.b(a2,d)
if((a2[d]+a6)*(h-i)*s<l-g-f+e){if(!(d<a3))return A.b(a4,d)
a4[d]=1}}}return a4}}
A.c0.prototype={
aa(a9,b0){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6=this,a7=b0*b0,a8=new Uint8Array(a7)
for(t=b0-1,s=a9.a,r=s-1.001,q=a9.b-1.001,p=a9.c,o=p.length,n=0;n<b0;++n){m=n/t
for(l=n*b0,k=0;k<b0;++k){j=k/t
i=a6.a
i===$&&A.ab()
h=a6.b
h===$&&A.ab()
g=1/(i*j+h*m+1)
h=a6.e
h===$&&A.ab()
i=a6.f
i===$&&A.ab()
f=a6.c
f===$&&A.ab()
e=B.c.L((h*j+i*m+f)*g,0,r)
f=a6.r
f===$&&A.ab()
i=a6.w
i===$&&A.ab()
h=a6.d
h===$&&A.ab()
d=B.c.L((f*j+i*m+h)*g,0,q)
c=B.c.M(e)
b=B.c.M(d)
a=e-c
a0=d-b
a1=b*s+c
a2=a1+s
h=l+k
if(!(a1>=0&&a1<o))return A.b(p,a1)
i=p[a1]
f=1-a
a3=a1+1
if(!(a3<o))return A.b(p,a3)
a3=p[a3]
if(!(a2>=0&&a2<o))return A.b(p,a2)
a4=p[a2]
a5=a2+1
if(!(a5<o))return A.b(p,a5)
a5=B.c.N((i*f+a3*a)*(1-a0)+(a4*f+p[a5]*a)*a0)
if(!(h<a7))return A.b(a8,h)
a8[h]=a5}}return new A.bm(b0,b0,a8)}}
A.cr.prototype={
$2(b3,b4){var t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,c,b,a,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9,b0,b1=this,b2=b1.b
if(b4<b2*2)return
t=b3.length
if(0>=t)return A.b(b3,0)
s=b3[0]
r=b1.c
q=b1.d
p=r+q
o=-r-q
for(n=p,m=s,l=m,k=l,j=0,i=0;i<b4;++i){if(!(i<t))return A.b(b3,i)
h=b3[i]
g=B.a.C(h,r)
f=B.a.H(h,r)
e=g+f
if(e<p){p=e
s=h}if(e>j){j=e
m=h}d=g-f
if(d<n){n=d
l=h}if(d>o){o=d
k=h}}t=A.q([],u.O)
for(c=[s,k,m,l],b=u.X,a=0;a<4;++a){h=c[a]
t.push(new A.a4(B.a.C(h,r),B.a.H(h,r),b))}c=A.q([],u.u)
for(h=0;h<4;){b=t.length
if(!(h<b))return A.b(t,h)
a0=t[h];++h
a1=h%4
if(!(a1<b))return A.b(t,a1)
c.push(a0.a7(t[a1]))}a2=B.b.a9(c,B.k)
a3=B.b.a9(c,B.l)
if(a2<b2*0.25||a2<a3*0.48||a2<90)return
if(!A.cY(t))return
a4=A.df(t).aa(b1.e,270).X(10,10)
for(b2=[!1,!0],c=a4.length,a5=0,a=0;a<2;++a){a6=b2[a]
for(a7=1;a7<9;++a7){for(b=a7*30,a8=b-7,b+=7,a9=0;a8<=b;++a8){for(a0=a8*270,b0=0,h=4;h<266;++h){a1=a6?h*270+a8:a0+h
if(!(a1>=0&&a1<c))return A.b(a4,a1)
b0+=a4[a1]}a9=Math.max(a9,b0)}a5+=Math.pow(a9/262,1.5)}}a5*=Math.sqrt(a2*a3/(r*q))
b2=b1.a
if(a5>b2.b&&a5>1.65){b2.a=t
b2.b=a5}},
$S:0}
A.c2.prototype={
gaA(){var t,s
if(this.d>=0.6){t=this.a
s=A.M(t)
s=new A.aP(t,s.h("ao(1)").a(new A.c3()),s.h("aP<1>")).gj(0)>=12
t=s}else t=!1
return t}}
A.c3.prototype={
$1(a){return A.aj(a)>0},
$S:7}
A.cs.prototype={
$5(a,b,c,d,e){var t,s,r,q,p,o,n,m,l,k,j,i=u.a
i.a(a)
A.cL(b)
A.cL(c)
i.a(d)
A.ak(e)
t=A.en(A.aj(b),A.aj(c),a)
i=e.length===0
if(!i){s=A.q([],u.O)
for(r=u.j.a(B.t.au(e,null)),q=r.length,p=u.X,o=0;o<r.length;r.length===q||(0,A.bN)(r),++o){n=r[o]
m=J.cR(n)
s.push(new A.a4(A.cM(m.m(n,0)),A.cM(m.m(n,1)),p))}l=s}else l=A.fD(t)
if(l==null||!A.cY(l))return A.cW(A.cC(["detected",!1],u.N,u.y))
s=new A.bP(new Float32Array(21194))
s.ad(d)
k=A.fK(t,l,s)
s=A.q([],u.b)
for(r=l.length,q=u.u,o=0;o<l.length;l.length===r||(0,A.bN)(l),++o){n=l[o]
s.push(A.q([n.a,n.b],q))}if(i&&!k.gaA())return A.cW(A.cC(["detected",!1,"outline",s],u.N,u.K))
i=k.c
j=new Uint8Array(A.dE(i.c))
r=k.b
r=A.d9(r,r.$ti.c)
return A.cW(A.cC(["detected",!0,"outline",s,"digits",k.a,"uncertain",r,"preview",j,"size",i.a],u.N,u.K))},
$S:8};(function aliases(){var t=J.S.prototype
t.ac=t.i})();(function installTearOffs(){var t=hunkHelpers.installStaticTearOff
t(A,"fI",2,null,["$1$2","$2"],["dS",function(a,b){return A.dS(a,b,u.H)}],1,0)
t(A,"fH",2,null,["$1$2","$2"],["dR",function(a,b){return A.dR(a,b,u.H)}],1,0)})();(function inheritance(){var t=hunkHelpers.mixin,s=hunkHelpers.inherit,r=hunkHelpers.inheritMany
s(A.h,null)
r(A.h,[A.cA,J.bh,A.aI,J.X,A.m,A.c4,A.c,A.a2,A.aA,A.aQ,A.w,A.a6,A.y,A.c5,A.c_,A.u,A.bY,A.az,A.bK,A.G,A.bG,A.cc,A.aT,A.ag,A.bJ,A.aW,A.k,A.bc,A.be,A.aJ,A.Z,A.aF,A.bA,A.a4,A.bP,A.bm,A.c0,A.c2])
r(J.bh,[J.bj,J.au,J.ax,J.ad,J.ae,J.av,J.aw])
r(J.ax,[J.S,J.n,A.a3,A.aD])
r(J.S,[J.bv,J.aN,J.I])
s(J.bi,A.aI)
s(J.bV,J.n)
r(J.av,[J.at,J.bk])
r(A.m,[A.ay,A.aM,A.bl,A.bE,A.by,A.bF,A.b8,A.P,A.aO,A.bD,A.aK,A.bd])
r(A.c,[A.e,A.J,A.aP])
r(A.e,[A.B,A.a1,A.aS])
r(A.B,[A.aL,A.K,A.bI])
s(A.Y,A.J)
s(A.ah,A.a6)
s(A.b0,A.ah)
r(A.y,[A.bg,A.bb,A.bB,A.cm,A.co,A.cq,A.c3,A.cs])
s(A.a_,A.bg)
s(A.aG,A.aM)
r(A.bB,[A.bz,A.ac])
r(A.u,[A.a0,A.aR,A.bH])
r(A.bb,[A.cn,A.bZ,A.cf,A.cr])
r(A.aD,[A.bn,A.v])
r(A.v,[A.aX,A.aZ])
s(A.aY,A.aX)
s(A.aB,A.aY)
s(A.b_,A.aZ)
s(A.aC,A.b_)
r(A.aB,[A.bo,A.bp])
r(A.aC,[A.bq,A.br,A.bs,A.bt,A.bu,A.aE,A.F])
s(A.ai,A.bF)
s(A.aU,A.aR)
s(A.b1,A.ag)
s(A.aV,A.b1)
s(A.bW,A.bc)
s(A.bX,A.be)
r(A.P,[A.aH,A.bf])
t(A.aX,A.k)
t(A.aY,A.w)
t(A.aZ,A.k)
t(A.b_,A.w)})()
var v={G:typeof self!="undefined"?self:globalThis,typeUniverse:{eC:new Map(),tR:{},eT:{},tPV:{},sEA:[]},mangledGlobalNames:{a:"int",f:"double",O:"num",t:"String",ao:"bool",aF:"Null",j:"List",h:"Object",fP:"Map",o:"JSObject"},mangledNames:{},types:["~(as,a)","0^(0^,0^)<O>","@(@)","@(@,t)","@(t)","~(h?,h?)","h?(h?)","ao(a)","h?(F,f,f,F,t)"],interceptorsByTag:null,leafTags:null,arrayRti:Symbol("$ti"),rttc:{"2;confidence,digit":(a,b)=>c=>c instanceof A.b0&&a.b(c.a)&&b.b(c.b)}}
A.eM(v.typeUniverse,JSON.parse('{"I":"S","bv":"S","aN":"S","fQ":"a3","bj":{"ao":[],"i":[]},"au":{"i":[]},"ax":{"o":[]},"S":{"o":[]},"n":{"j":["1"],"e":["1"],"o":[],"c":["1"]},"bi":{"aI":[]},"bV":{"n":["1"],"j":["1"],"e":["1"],"o":[],"c":["1"]},"X":{"D":["1"]},"av":{"f":[],"O":[]},"at":{"f":[],"a":[],"O":[],"i":[]},"bk":{"f":[],"O":[],"i":[]},"aw":{"t":[],"i":[]},"ay":{"m":[]},"e":{"c":["1"]},"B":{"e":["1"],"c":["1"]},"aL":{"B":["1"],"e":["1"],"c":["1"],"B.E":"1","c.E":"1"},"a2":{"D":["1"]},"J":{"c":["2"],"c.E":"2"},"Y":{"J":["1","2"],"e":["2"],"c":["2"],"c.E":"2"},"aA":{"D":["2"]},"K":{"B":["2"],"e":["2"],"c":["2"],"B.E":"2","c.E":"2"},"aP":{"c":["1"],"c.E":"1"},"aQ":{"D":["1"]},"b0":{"ah":[],"a6":[]},"bg":{"y":[],"R":[]},"a_":{"y":[],"R":[]},"aG":{"m":[]},"bl":{"m":[]},"bE":{"m":[]},"y":{"R":[]},"bb":{"y":[],"R":[]},"bB":{"y":[],"R":[]},"bz":{"y":[],"R":[]},"ac":{"y":[],"R":[]},"by":{"m":[]},"a0":{"u":["1","2"],"d7":["1","2"],"u.K":"1","u.V":"2"},"a1":{"e":["1"],"c":["1"],"c.E":"1"},"az":{"D":["1"]},"ah":{"a6":[]},"F":{"bC":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"a3":{"o":[],"ba":[],"i":[]},"aD":{"o":[]},"bK":{"ba":[]},"bn":{"cx":[],"o":[],"i":[]},"v":{"A":["1"],"o":[]},"aB":{"k":["f"],"v":["f"],"j":["f"],"A":["f"],"e":["f"],"o":[],"c":["f"],"w":["f"]},"aC":{"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"]},"bo":{"bR":[],"k":["f"],"v":["f"],"j":["f"],"A":["f"],"e":["f"],"o":[],"c":["f"],"w":["f"],"i":[],"k.E":"f"},"bp":{"bS":[],"k":["f"],"v":["f"],"j":["f"],"A":["f"],"e":["f"],"o":[],"c":["f"],"w":["f"],"i":[],"k.E":"f"},"bq":{"bT":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"br":{"as":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"bs":{"bU":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"bt":{"c7":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"bu":{"c8":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"aE":{"c9":[],"k":["a"],"v":["a"],"j":["a"],"A":["a"],"e":["a"],"o":[],"c":["a"],"w":["a"],"i":[],"k.E":"a"},"bF":{"m":[]},"ai":{"m":[]},"aR":{"u":["1","2"]},"aU":{"aR":["1","2"],"u":["1","2"],"u.K":"1","u.V":"2"},"aS":{"e":["1"],"c":["1"],"c.E":"1"},"aT":{"D":["1"]},"aV":{"ag":["1"],"cF":["1"],"e":["1"],"c":["1"]},"aW":{"D":["1"]},"ag":{"cF":["1"],"e":["1"],"c":["1"]},"b1":{"ag":["1"],"cF":["1"],"e":["1"],"c":["1"]},"bH":{"u":["t","@"],"u.K":"t","u.V":"@"},"bI":{"B":["t"],"e":["t"],"c":["t"],"B.E":"t","c.E":"t"},"f":{"O":[]},"a":{"O":[]},"j":{"e":["1"],"c":["1"]},"b8":{"m":[]},"aM":{"m":[]},"P":{"m":[]},"aH":{"m":[]},"bf":{"m":[]},"aO":{"m":[]},"bD":{"m":[]},"aK":{"m":[]},"bd":{"m":[]},"aJ":{"m":[]},"bU":{"j":["a"],"e":["a"],"c":["a"]},"bC":{"j":["a"],"e":["a"],"c":["a"]},"c9":{"j":["a"],"e":["a"],"c":["a"]},"bT":{"j":["a"],"e":["a"],"c":["a"]},"c7":{"j":["a"],"e":["a"],"c":["a"]},"as":{"j":["a"],"e":["a"],"c":["a"]},"c8":{"j":["a"],"e":["a"],"c":["a"]},"bR":{"j":["f"],"e":["f"],"c":["f"]},"bS":{"j":["f"],"e":["f"],"c":["f"]}}'))
A.eL(v.typeUniverse,JSON.parse('{"e":1,"v":1,"b1":1,"bc":2,"be":2}'))
var u=(function rtii(){var t=A.cQ
return{J:t("ba"),Y:t("cx"),V:t("e<@>"),C:t("m"),B:t("bR"),q:t("bS"),Z:t("R"),n:t("a_<f>"),W:t("bT"),k:t("as"),U:t("bU"),R:t("c<@>"),_:t("c<a>"),b:t("n<j<f>>"),f:t("n<h>"),O:t("n<a4<f>>"),s:t("n<t>"),u:t("n<f>"),r:t("n<@>"),t:t("n<a>"),e:t("n<bC?>"),T:t("au"),m:t("o"),g:t("I"),p:t("A<@>"),j:t("j<@>"),a:t("F"),P:t("aF"),K:t("h"),X:t("a4<f>"),L:t("fR"),F:t("+()"),N:t("t"),l:t("i"),D:t("c7"),v:t("c8"),h:t("c9"),E:t("bC"),o:t("aN"),A:t("aU<h?,h?>"),y:t("ao"),i:t("f"),z:t("@"),S:t("a"),c:t("d6<aF>?"),G:t("o?"),M:t("j<@>?"),Q:t("h?"),w:t("t?"),d:t("bJ?"),x:t("ao?"),I:t("f?"),a3:t("a?"),ae:t("O?"),H:t("O"),cQ:t("~(t,@)")}})();(function constants(){B.y=J.bh.prototype
B.b=J.n.prototype
B.a=J.at.prototype
B.c=J.av.prototype
B.z=J.I.prototype
B.A=J.ax.prototype
B.i=A.F.prototype
B.j=J.bv.prototype
B.e=J.aN.prototype
B.l=new A.a_(A.fH(),u.n)
B.k=new A.a_(A.fI(),u.n)
B.f=function getTagFallback(o) {
  var s = Object.prototype.toString.call(o);
  return s.substring(8, s.length - 1);
}
B.m=function() {
  var toStringFunction = Object.prototype.toString;
  function getTag(o) {
    var s = toStringFunction.call(o);
    return s.substring(8, s.length - 1);
  }
  function getUnknownTag(object, tag) {
    if (/^HTML[A-Z].*Element$/.test(tag)) {
      var name = toStringFunction.call(object);
      if (name == "[object Object]") return null;
      return "HTMLElement";
    }
  }
  function getUnknownTagGenericBrowser(object, tag) {
    if (object instanceof HTMLElement) return "HTMLElement";
    return getUnknownTag(object, tag);
  }
  function prototypeForTag(tag) {
    if (typeof window == "undefined") return null;
    if (typeof window[tag] == "undefined") return null;
    var constructor = window[tag];
    if (typeof constructor != "function") return null;
    return constructor.prototype;
  }
  function discriminator(tag) { return null; }
  var isBrowser = typeof HTMLElement == "function";
  return {
    getTag: getTag,
    getUnknownTag: isBrowser ? getUnknownTagGenericBrowser : getUnknownTag,
    prototypeForTag: prototypeForTag,
    discriminator: discriminator };
}
B.r=function(getTagFallback) {
  return function(hooks) {
    if (typeof navigator != "object") return hooks;
    var userAgent = navigator.userAgent;
    if (typeof userAgent != "string") return hooks;
    if (userAgent.indexOf("DumpRenderTree") >= 0) return hooks;
    if (userAgent.indexOf("Chrome") >= 0) {
      function confirm(p) {
        return typeof window == "object" && window[p] && window[p].name == p;
      }
      if (confirm("Window") && confirm("HTMLElement")) return hooks;
    }
    hooks.getTag = getTagFallback;
  };
}
B.n=function(hooks) {
  if (typeof dartExperimentalFixupGetTag != "function") return hooks;
  hooks.getTag = dartExperimentalFixupGetTag(hooks.getTag);
}
B.q=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Firefox") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "GeoGeolocation": "Geolocation",
    "Location": "!Location",
    "WorkerMessageEvent": "MessageEvent",
    "XMLDocument": "!Document"};
  function getTagFirefox(o) {
    var tag = getTag(o);
    return quickMap[tag] || tag;
  }
  hooks.getTag = getTagFirefox;
}
B.p=function(hooks) {
  if (typeof navigator != "object") return hooks;
  var userAgent = navigator.userAgent;
  if (typeof userAgent != "string") return hooks;
  if (userAgent.indexOf("Trident/") == -1) return hooks;
  var getTag = hooks.getTag;
  var quickMap = {
    "BeforeUnloadEvent": "Event",
    "DataTransfer": "Clipboard",
    "HTMLDDElement": "HTMLElement",
    "HTMLDTElement": "HTMLElement",
    "HTMLPhraseElement": "HTMLElement",
    "Position": "Geoposition"
  };
  function getTagIE(o) {
    var tag = getTag(o);
    var newTag = quickMap[tag];
    if (newTag) return newTag;
    if (tag == "Object") {
      if (window.DataView && (o instanceof window.DataView)) return "DataView";
    }
    return tag;
  }
  function prototypeForTagIE(tag) {
    var constructor = window[tag];
    if (constructor == null) return null;
    return constructor.prototype;
  }
  hooks.getTag = getTagIE;
  hooks.prototypeForTag = prototypeForTagIE;
}
B.o=function(hooks) {
  var getTag = hooks.getTag;
  var prototypeForTag = hooks.prototypeForTag;
  function getTagFixed(o) {
    var tag = getTag(o);
    if (tag == "Document") {
      if (!!o.xmlVersion) return "!Document";
      return "!HTMLDocument";
    }
    return tag;
  }
  function prototypeForTagFixed(tag) {
    if (tag == "Document") return null;
    return prototypeForTag(tag);
  }
  hooks.getTag = getTagFixed;
  hooks.prototypeForTag = prototypeForTagFixed;
}
B.h=function(hooks) { return hooks; }

B.t=new A.bW()
B.d=new A.c4()
B.u=new A.Z("Invalid outline.")
B.v=new A.Z("Invalid input size.")
B.w=new A.Z("Unsupported digit model.")
B.x=new A.Z("Degenerate corners")
B.B=new A.bX(null)
B.C=A.H("ba")
B.D=A.H("cx")
B.E=A.H("bR")
B.F=A.H("bS")
B.G=A.H("bT")
B.H=A.H("as")
B.I=A.H("bU")
B.J=A.H("h")
B.K=A.H("c7")
B.L=A.H("c8")
B.M=A.H("c9")
B.N=A.H("bC")})();(function staticFields(){$.ca=null
$.C=A.q([],u.f)
$.dd=null
$.d3=null
$.d2=null
$.dP=null
$.dM=null
$.dU=null
$.ck=null
$.cp=null
$.cU=null
$.cb=A.q([],A.cQ("n<j<h>?>"))})();(function lazyInitializers(){var t=hunkHelpers.lazyFinal
t($,"fO","cZ",()=>A.fv("_$dart_dartClosure"))
t($,"h2","e5",()=>A.q([new J.bi()],A.cQ("n<aI>")))
t($,"fS","dW",()=>A.L(A.c6({
toString:function(){return"$receiver$"}})))
t($,"fT","dX",()=>A.L(A.c6({$method$:null,
toString:function(){return"$receiver$"}})))
t($,"fU","dY",()=>A.L(A.c6(null)))
t($,"fV","dZ",()=>A.L(function(){var $argumentsExpr$="$arguments$"
try{null.$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"fY","e1",()=>A.L(A.c6(void 0)))
t($,"fZ","e2",()=>A.L(function(){var $argumentsExpr$="$arguments$"
try{(void 0).$method$($argumentsExpr$)}catch(s){return s.message}}()))
t($,"fX","e0",()=>A.L(A.dj(null)))
t($,"fW","e_",()=>A.L(function(){try{null.$method$}catch(s){return s.message}}()))
t($,"h0","e4",()=>A.L(A.dj(void 0)))
t($,"h_","e3",()=>A.L(function(){try{(void 0).$method$}catch(s){return s.message}}()))
t($,"h1","cv",()=>A.cu(B.J))})();(function nativeSupport(){!function(){var t=function(a){var n={}
n[a]=1
return Object.keys(hunkHelpers.convertToFastObject(n))[0]}
v.getIsolateTag=function(a){return t("___dart_"+a+v.isolateTag)}
var s="___dart_isolate_tags_"
var r=Object[s]||(Object[s]=Object.create(null))
var q="_ZxYxX"
for(var p=0;;p++){var o=t(q+"_"+p+"_")
if(!(o in r)){r[o]=1
v.isolateTag=o
break}}v.dispatchPropertyName=v.getIsolateTag("dispatch_record")}()
hunkHelpers.setOrUpdateInterceptorsByTag({ArrayBuffer:A.a3,SharedArrayBuffer:A.a3,ArrayBufferView:A.aD,DataView:A.bn,Float32Array:A.bo,Float64Array:A.bp,Int16Array:A.bq,Int32Array:A.br,Int8Array:A.bs,Uint16Array:A.bt,Uint32Array:A.bu,Uint8ClampedArray:A.aE,CanvasPixelArray:A.aE,Uint8Array:A.F})
hunkHelpers.setOrUpdateLeafTags({ArrayBuffer:true,SharedArrayBuffer:true,ArrayBufferView:false,DataView:true,Float32Array:true,Float64Array:true,Int16Array:true,Int32Array:true,Int8Array:true,Uint16Array:true,Uint32Array:true,Uint8ClampedArray:true,CanvasPixelArray:true,Uint8Array:false})
A.v.$nativeSuperclassTag="ArrayBufferView"
A.aX.$nativeSuperclassTag="ArrayBufferView"
A.aY.$nativeSuperclassTag="ArrayBufferView"
A.aB.$nativeSuperclassTag="ArrayBufferView"
A.aZ.$nativeSuperclassTag="ArrayBufferView"
A.b_.$nativeSuperclassTag="ArrayBufferView"
A.aC.$nativeSuperclassTag="ArrayBufferView"})()
Function.prototype.$1=function(a){return this(a)}
Function.prototype.$2=function(a,b){return this(a,b)}
Function.prototype.$0=function(){return this()}
Function.prototype.$5=function(a,b,c,d,e){return this(a,b,c,d,e)}
Function.prototype.$4=function(a,b,c,d){return this(a,b,c,d)}
Function.prototype.$3=function(a,b,c){return this(a,b,c)}
Function.prototype.$1$1=function(a){return this(a)}
convertAllToFastObject(w)
convertToFastObject($);(function(a){if(typeof document==="undefined"){a(null)
return}if(typeof document.currentScript!="undefined"){a(document.currentScript)
return}var t=document.scripts
function onLoad(b){for(var r=0;r<t.length;++r){t[r].removeEventListener("load",onLoad,false)}a(b.target)}for(var s=0;s<t.length;++s){t[s].addEventListener("load",onLoad,false)}})(function(a){v.currentScript=a
var t=A.fF
if(typeof dartMainRunner==="function"){dartMainRunner(t,[])}else{t([])}})})()