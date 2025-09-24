var id1=0;
var id2=0;
var id3=0;
var scroll=true;
var lastMsg="";
var divIndex=0;
var colors=["00","99","FF"];
$(document).ready(function(){
	init();
	getMessage();
	showOnline();
	session();
    id1=window.setInterval("showOnline()",2000);
	id2=window.setInterval("getMessage()",1000);
	id3=window.setInterval("session()",5000);
});

$(document).click(function(){
		window.document.title="小眾音樂online"
});

$(document).keydown(function(e){
		e=e?e:event;
		if(e.keyCode==13){
			sendMessage($$("send"));
		}
});

function init(){
	$("#span2").text("正在初始化聊天表情...");
	for(var i=0;i<=11;i++){
		$("#editor_face_menu").append("<img src=\"face/" + i + ".gif\" alt=\"\" onclick=\"setFace(this);\" /> ");
	} 
	$("#span2").text("正在初始化聊天文本颜色...");
	for(var i=0;i<colors.length;i++){
		for(var j=0;j<colors.length;j++){
			for(var k=0;k<colors.length;k++){
				co="#" + colors[i] + colors[j] + colors[k];
                $("#editor_color_menu").append("<input type=\"button\" style=\"border:0px;margin:1px;width:15px;height:15px;background-color:" + co + "\" onclick=\"setColor(this);\" />");
            }
        }
    }
    $("#span2").text("");
}
//滚动
function scrollB(){
    scroll= !scroll;
    $("#scro").text(scroll?"锁屏":"滚屏");
}


//获取聊天信息
function getMessage(){
	var sendUrl="rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url	: "getMessage.asp",
 	data	: sendUrl,
 	success	: function(msg){
 	        if(msg!=lastMsg){
 	            lastMsg=msg;
			    $("#content").html(msg);
			    window.document.title="【有消息】";
			    play();
			    $("#span1").html("");
			}
			if(scroll){
			    $("#content").scrollTop(2000);
			}
		},
	error 	: function(){
			$("#span1").html("<img src='img/loading.gif' />");
		}
	}); 
	return true;
}

//发送信息
function sendMessage(obj) {
    var sendUrl = "";
    var towho = $("input[name=stowho]").val();
    var fcolor = $("input[name=sfcolor]").val();
    var fface = $("input[name=slist]").val();
    var tomsg = $("textarea[name=smess]").val();

    // 检查输入
    if (tomsg == "" && fface == "") {
        showStip(obj, "表情和文字至少二选一!", 10, -30);
        return false;
    }
    if (tomsg.length > 1024) {
        showStip(obj, "内容不能超过1024字!", 10, -30);
        return false;
    }

    // 使用 encodeURIComponent 替代 encodeURI，确保特殊字符被正确编码
    sendUrl = "towho=" + encodeURIComponent(towho) +
              "&fcolor=" + encodeURIComponent(fcolor) +
              "&fface=" + encodeURIComponent(fface) +
              "&tomsg=" + encodeURIComponent(tomsg) +
              "&rnd=" + encodeURIComponent(Math.random());

    $.ajax({
        type: "post",
        async: true,
        url: "sendMessage.asp",
        data: sendUrl,
        success: function(msg) {
            if (msg == "err") {
                showStip("usersinfo", "请输入昵称!", 50, -38);
            } else if (msg == "fast") {
                showStip(obj, "发言太快!", 10, -30);
            } else {
                if (obj) {
                    showStip(obj, "发送成功!", 10, -30);
                }
                $("input[name=smess]").val("");
                $("#span1").html("");
                $("#stip").fadeOut();
            }
        },
        error: function() {
            $("#span1").html("<img src='img/loading.gif'>");
        }
    });

    $("input[name=slist]").val("");
    $("input[name=smess]").val("");
    return true;
}

//登录
function login(){
	var username=$("input[name=username]").val();
	if(username=="" || username==null){alert("请输入昵称!");return false;}
	if(username.length>10){alert("昵称不超过10个字符!");return false;}
	var sendUrl="username=" + escape(username) + "&type=login&rnd=" + Math.random();
	var sessionValue="";
	$.ajax({
 	type	: "post",
	async	: true,
 	url 	: "login.asp",
 	data	: sendUrl,
 	success	: function(msg){
 	            if(msg=="yes"){
			        session();
			        showStip("Img2","登陆成功!",10,-30);
			        $("#span1").html("");
			    }else if(msg=="has"){
			        alert("请使用其他用户名!此用户名已存在!");
			    }else if(msg=="space"){
			        alert("请输入用户名!");		    
			    }
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif'/>");}
	}); 
}

//退出登录 
function logout(){
    if(!ask()){return false;}
	var sendUrl="type=logout&rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url 	: "login.asp",
 	data	: sendUrl,
 	success	: function(msg){
 	                session();
			        showStip("Img2","退出成功!",10,-30);		    
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif'/>");}
	}); 
}


//查看用户是否在线
function session(){
	var sendUrl="type=checkonline&rnd=" + Math.random();
	var sessionValue="";
	$.ajax({
 	type	: "post",
	async	: true,
 	url	    : "loadonline.asp",
 	data	: sendUrl,
 	success	: function(msg){
	            var online=msg;
	            if(online==""){
	            	$("#isonline").html("");
	            	$("#usersinfo").fadeIn();
	            }else{
		            $("#isonline").html(online + " <a href='#' onclick='logout();'>退出</a> <a href='javascript:void(0);' onclick='scrollB();' id='scro'>锁屏</a> <a href='gettalk.asp' target ='_blank'>记录</a>");
		            $("#usersinfo").hide();
	            }
	            sessionValue=msg;
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif'/>");}
	}); 
	return sessionValue;
}

//设置对话对象
function setTo(user){
	$("input[name=stowho]").val(user);
}

//显示在线用户名
function showOnline(){
    kickUser();
	var sendUrl="type=showonline&rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url	    : "loadonline.asp",
 	data	: sendUrl,
 	success	: function(msg){
			$("#user_online").html(msg);
			$("#span1").html("");
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif'/>");}
	}); 
	return true;
}

//系统踢人
function kickUser(){
	var sendUrl="type=kickmuti&rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url 	: "online.asp",
 	data	: sendUrl,
 	success	: function(msg){
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif'/>");}
	}); 
	return true;
}

//管理员踢人
function kickUserSingle(uname){
    if(!ask()){return false;}
	var sendUrl="type=kicksingle&username=" + escape(uname) + "&rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url 	: "online.asp",
 	data	: sendUrl,
 	success	: function(msg){
 	            if(msg=="noadmin"){
 	                showStip("Img2","对不起,您没有权限!",10,-30); 	            
 	            }
 	            if(msg=="yes"){
 	                showStip("Img2","成功踢出 " + uname + "!",10,-30);
 	            } 	            
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif' />");}
	}); 
	return true;
}

//管理员删除信息
function delMsg(id){
    if(!ask()){return false;}
	var sendUrl="type=delmsg&id=" + id + "&rnd=" + Math.random();
	$.ajax({
 	type	: "post",
	async	: true,
 	url 	: "online.asp",
 	data	: sendUrl,
 	success	: function(msg){
 	            if(msg=="noadmin"){
 	                showStip("Img2","对不起,您没有权限!",10,-30); 	            
 	            }
 	            if(msg=="yes"){
 	                showStip("Img2","成功删除信息!",10,-30);
 	            }
		},
	error 	: function(){$("#span1").html("<img src='img/loading.gif' />");}
	}); 
	return true;
}

//菜单
function showMenu(indexw,obj){
    var point=absolutePoint(obj);
    var ob=((indexw==0)?'#editor_color_menu':'#editor_face_menu');
    var cb=((indexw==0)?'#editor_face_menu':'#editor_color_menu');
/*    $(ob).css({'border':'1px #dddddd solid','background-color':'#ffffff'});*/
    if($(ob).is(':visible')){
        $(ob).fadeOut();
    }else{
        $(cb).fadeOut();
        $(ob).fadeIn();
        $(ob).css({"display":"block","left":point.x,"top":point.y+15}); 
    }
}

//设置颜色
function setColor(obj){
    $('input[name=sfcolor]').val($(obj).css('background-color'));
    $('#editor_color_menu').fadeOut();
    $("input[name=smess]").focus()
}

//设置表情
function setFace(obj){
    $('input[name=slist]').val($(obj).attr('src'));
    $('#editor_face_menu').fadeOut();
    $("input[name=smess]").focus();
    showStip("talkface","已选择表情:<img src='" + $(obj).attr('src') + "' style='vertical-align:top;' />",0,-30);
}

//显示小提示
function showStip(target,txt,x,y){
    var obj=typeof target=="string" ?$$(target):target
    var point=absolutePoint(obj);
    $("#tit").html(txt);
    $("#stip").click(function(){$(this).fadeOut()});
    $("#stip").css({"cursor":"pointer","top":point.y+1,"left":point.x+x}).fadeIn("fast");
}

function ask(){
    return window.confirm("确定执行此操作?")?true:false
}