extends RefCounted
# Keep the update destination independent of server-supplied data.
const PAGE="https://github.com/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest"
const ENDPOINTS=[
	"https://api.github.com/repos/henrypandragon/THE-ANGER-OF-ZHICHENG/releases/latest",
	PAGE+"/download/version.json"
]
enum { CLOSED, CHECKING, CURRENT, DIFFERENT, FAILED }
var state:=CLOSED
var installed:String="v"+str(ProjectSettings.get_setting("application/config/version"))
var latest:=""
var verified_at:=0
var request:HTTPRequest
signal finished

static func read_tag(code:int,body:PackedByteArray)->String:
	if code!=200: return ""
	var payload=JSON.parse_string(body.get_string_from_utf8())
	if not payload is Dictionary or payload.get("draft",false) or payload.get("prerelease",false): return ""
	var tag=payload.get("tag_name")
	if not tag is String or not tag.begins_with("v") or tag.length()>32: return ""
	var parts=tag.substr(1).split(".")
	if parts.size()!=3: return ""
	for digits in parts:
		if digits.is_empty() or digits.length()>9 or str(digits.to_int())!=digits or digits.begins_with("-"): return ""
	return tag

func close()->void:
	state=CLOSED
	latest=""
	verified_at=0
	if is_instance_valid(request):
		request.cancel_request()
		request.queue_free()
	request=null

func begin(page:Node)->void:
	close()
	state=CHECKING
	_fetch(page,0)

func _fetch(page:Node,index:int)->void:
	var http:=HTTPRequest.new()
	page.add_child(http)
	request=http
	http.timeout=7.0
	http.body_size_limit=1048576
	http.max_redirects=4
	http.request_completed.connect(_completed.bind(page,http,index),CONNECT_ONE_SHOT)
	var headers:=PackedStringArray(["User-Agent: Zhicheng-Windows/"+installed,"Cache-Control: no-cache"])
	if index==0: headers.append("Accept: application/vnd.github+json")
	if http.request(ENDPOINTS[index],headers)!=OK:
		_completed(HTTPRequest.RESULT_CANT_CONNECT,0,[],PackedByteArray(),page,http,index)

func _completed(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray,page:Node,http:HTTPRequest,index:int)->void:
	if request!=http or state!=CHECKING: return
	http.queue_free()
	request=null
	var tag:=read_tag(code,body) if result==HTTPRequest.RESULT_SUCCESS else ""
	if tag.is_empty() and index+1<ENDPOINTS.size():
		_fetch(page,index+1)
		return
	decide(tag)

func decide(tag:String)->void:
	latest=tag
	state=FAILED if tag.is_empty() else (CURRENT if tag==installed else DIFFERENT)
	verified_at=Time.get_ticks_msec()
	finished.emit()
