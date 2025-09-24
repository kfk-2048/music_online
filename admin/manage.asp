<%@LANGUAGE="VBSCRIPT" CODEPAGE="65001"%>
<%Session.CodePage=65001%>
<!--#include file="conn.asp"-->
<!--#include file="head.asp"-->
<head>
<style>
<!--
BODY{font:x-small 'Verdana';margin-right:1.5em}
.e{margin-left:1em;text-indent:-1em;margin-right:1em}
.m{color:blue}
.t{color:#990000}
.tx{font-weight:bold}
-->
</style>
</head>

<%
If Session(CookieName & "_flag")="" Then
	response.Redirect("index.asp")
end if
'//////////////////////////////
Select Case Request("action")
Case "manage"
	Call guide()
	Call manage()
	Call Footer()
Case "save_manage"
	Call guide()
	Call save_manage()	
	Call Footer()
Case "class_manage"
	Call guide()
	Call class_manage()
	Call Footer()
Case "save_class_manage"
	Call guide()
	Call save_class_manage()
	Call Footer()
Case "config"
	Call guide()
	Call config()
	Call Footer()
Case "save_config"
	Call guide()
	Call save_config()
	Call Footer()
Case "make_xml"
	Call guide()
	Call make_xml()
	Call Footer()
Case "show"
	Call guide()
	Call show()
	Call Footer()
Case "check_music_name"
	Call check_music_name()
Case "make_lrc"
	Call make_lrc()
	Call Footer()
Case Else
	Call guide()
	Call main()
	Call Footer()
End Select
If Errmsg<>"" Then cenfun_error()

sub guide()
%>



<table border="0" cellspacing="1" cellpadding="5" align=center class="tableBorder">
  <tr>
    <th>音乐列表管理</th>
  </tr>
  <tr>
    <td class="cmsRow"><a href="?">管理首页</a> | <a href="?action=manage">添加新歌</a> | <a href="?action=make_xml" title="所有的操作完成，最后请务必在这里生成xml文件方能更新信息！"><font color="#ff0000">生成列表</font></a></td>
  </tr>
</table>
<br>
<%
end sub

sub main()
dim num
dim cfclass_list
	sql="select classid,classname from cfplay_class order by sn"
	set rs=conn.execute(sql)
		if rs.bof or rs.eof then
			Errmsg=Errmsg&"<li>至少需要一个专辑，请先<a href=""?action=class_manage""><strong>添加</strong></a>！"
			cenfun_error()
			exit sub
		else
			cfclass_list=rs.GetRows()
		end if
	rs.close
	set rs=nothing
dim classid,classname
if request("classid")<>"" and IsNumeric(request("classid")) then
	classid=request("classid")
end if

dim selectm,selectkey,classsql
dim lrc_select
selectm=trim(request("selectm"))
selectkey=trim(request(trim("selectkey")))
	if selectkey="" then
		selectm=""
	end if
lrc_select=request("lrc_select")
%>
<table width="95%" border="0" align="center" cellpadding="0" cellspacing="1">
  <form name="form_search" method="post" action="?classid=<%=classid%>&page=<%=request("page")%>">
    <tr>
      <td align="center"><table border="0" align="center" cellpadding="2" cellspacing="0">
          <tr align="center">
            <td><select name='JumpClass' id="JumpClass" onChange="if(this.options[this.selectedIndex].value!='0'){location='?classId='+this.options[this.selectedIndex].value;}">
                <option value='' selected>所有专辑</option>
                <%
for num=0 to UBound(cfclass_list,2)
	response.write "<option value='"&cfclass_list(0,num)&"' "
	if trim(cfclass_list(0,num))=classid then
		response.write "selected"
	end if
	response.write ">"&cfclass_list(1,num)&"</option>"	
next
%>
              </select>
            </td>
            <td><strong>关键字</strong></td>
            <td><input name="selectkey" type="text" size="15" id="selectkey" onDblClick="this.value=''" value="<%=selectkey%>"></td>
            <td><select name="selectm" id="select">
                <option value="title">按名称</option>
                <option value="url" <%if selectm="url" then%>selected="selected"<%end if%>>按地址</option>
              </select>
            </td>
            <td><select name="lrc_select">
                <option value="">图片不限</option>
                <option value="0" <%if lrc_select="0" then%>selected="selected"<%end if%>>无图片</option>
                <option value="1" <%if lrc_select="1" then%>selected="selected"<%end if%>>有图片</option>
              </select>
            </td>
            <td><input type="submit" name="Submit2" value="搜 索"></td>
          </tr>
        </table></td>
    </tr>
  </form>
</table>
<table border="0" cellspacing="1" cellpadding="2" align=center class="tableBorder">
  <form name="form_main" method="post" action="?classid=<%=classid%>&page=<%=request("page")%>">
    <tr>
      <th height="25" colspan="9" align="center"><strong>内容列表</strong></th>
    </tr>
    <tr align="center" class="cmsRow">
      <td nowrap><input name="chkAll" type="checkbox" id="chkAll" onClick="CheckAll(this.form)" value="checkbox" /></td>
      <td nowrap>排序</td>
      <td nowrap>名称</td>
      <td>专辑</td>
      <td nowrap="nowrap">url / jpg</td>
      <td nowrap>更新时间</td>
    </tr>
    <%
'############################删除选项#######################################
dim selectid
selectid=request("selectid")  
if request("del")="删除所选" and selectid<>"" then
conn.execute("delete from cfplay_list where id in ("&selectid&")")
response.redirect Request.ServerVariables("HTTP_REFERER")
end if
'##############################专辑#########################################
  if classid<>"" and IsNumeric(classid) then
	 classsql="and classid="&classid
  end if
'#########################自动批量排序 desc倒序最新添加在最前######################################
dim sum,autosn
sum=1
autosn=Replace(trim(Request("autosn")),"'","")
if autosn<>"" then
set rs=conn.execute("select id from cfplay_list order by "&autosn&" desc")
do while not rs.eof
conn.execute("update cfplay_list set sn="&sum&" where id="&rs("id"))
sum=sum+1
rs.movenext
loop
rs.close
set rs=nothing
end if
 
'############################排序选项#######################################
if request("sn")="排序所选" and selectid<>"" then
'response.Write ""
dim selectidlist
    selectidlist=split(selectid,", ")
'response.Write ""
 for i=0 to ubound(selectidlist)
if IsNumeric(request.form("sn"&selectidlist(i))) then 
conn.execute("update cfplay_list set sn="&request.form("sn"&selectidlist(i))&" where id="&int(selectidlist(i))&"")
end if
 next

'response.redirect Request.ServerVariables("HTTP_REFERER")
'response.Redirect "?classid="&request("classid")
end if

'#############################分页显示######################################
    dim CurrentPage,totalnumber,page_count,MaxPerPage,Pagenumber
    MaxPerPage=30 '每页显示数目
	CurrentPage=request("page")
	if CurrentPage="" or not IsNumeric(CurrentPage) then
		CurrentPage=1
	else
		CurrentPage=clng(CurrentPage)
		if err then
			CurrentPage=1
			err.clear
		end if
	end if

'##########  查询过滤  ############
dim sql1
	sql1=" order by sn,lasttime desc "
select case selectm
	case ""
        sql=" InStr(1,LCase(Title),LCase('"&selectkey&"'),0)<>0 "&classsql&" "
	case "title"
        sql=" InStr(1,LCase(Title),LCase('"&selectkey&"'),0)<>0 "&classsql&" "
	case "url"
        sql=" InStr(1,LCase(Title),LCase('"&selectkey&"'),0)<>0 "&classsql&" "
	case else
        sql=" 1=1 "&classsql&" "
end select
if lrc_select="0" then
	sql=sql&" and lrc='' "
elseif lrc_select="1" then
	sql=sql&" and lrc<>'' "
end if

Set Rs=conn.execute("Select count(id) From cfplay_list Where "&sql&" ")
totalnumber=Rs(0)
Rs.close:Set Rs=Nothing

set rs=conn.execute("select id,classid,title,url,lrc,lasttime,sn from cfplay_list where "&sql&" "&sql1&" ")
'##########分页############		  
    if err.number<>0 or (rs.eof And rs.bof) then
		Response.Write "<tr><td colspan=8 align=center class=cmsRow><font color=#ff0000>没有找到相关信息！</font></td></tr>"
   	else
  	if totalnumber mod MaxPerPage=0 then
     		Pagenumber= totalnumber \ MaxPerPage
  	else
     		Pagenumber= totalnumber \ MaxPerPage+1
  	end if
	RS.MoveFirst
	if CurrentPage > Pagenumber then CurrentPage = Pagenumber
   	if CurrentPage<1 then CurrentPage=1
	RS.Move (CurrentPage-1) * MaxPerPage
	page_count=0	
    do while not rs.eof and page_count < Clng(MaxPerPage)
%>
    <tr class="cmsRow" onMouseOver="this.style.backgroundColor='#E4E4E4'" onMouseOut="this.style.backgroundColor=''">
      <td align="center"><input name="selectid" type="checkbox" id="selectid" value="<%=rs("id")%>"></td>
      <td align="center"><input type="text" name="sn<%=rs("id")%>" id="sn<%=rs("id")%>" size="3" maxlength="6" value="<%=rs("sn")%>"></td>
      <td nowrap="nowrap"><a href="?action=manage&manage=edit&classid=<%=classid%>&id=<%=rs("id")%>" title="点击修改"><%=rs("title")%></a></td>
      <td align="center" nowrap><%
classname="未分类"
for num=0 to UBound(cfclass_list,2)
	if trim(cfclass_list(0,num))=trim(rs("classid")) then
		classname="<a href=?classid="&cfclass_list(0,num)&">"&cfclass_list(1,num)&"</a>"
	end if
next
response.write classname
%></td>
      <td align="center"><a href="<%=rs("url")%>" target="_blank"><img src="images/mp3.gif" width="16" height="16" border="0" /></a>
        <%if rs("lrc")<>"" then%>
        <a href="<%=rs("lrc")%>" target="_blank"><img src="images/jpg.gif" width="16" height="16" border="0" /></a>
        <%else response.write("<img src=""images/null.gif"" width=""16"" height=""16"" border=""0"" /> ") end if%>
        </td>
      <td align="center" nowrap><%=FormatDateTime(rs("lasttime"),2)%></td>
    </tr>
    <%
		page_count=page_count+1
		rs.movenext
	loop
	end if
	rs.close
	set rs=nothing
'########################################end############################################
%>
    <tr>
      <td height="30" colspan="9" align="center" class="cmsRow"> 对选项进行操作：
        <input type="submit" name="sn" value="排序所选">
        <select name="autosn" id="select" onChange="{if(confirm('确定对以上所有内容重新排序吗?')){submit();}return false;}">
          <option value="">自动排序</option>
          <option value="addtime">按添加时间</option>
          <option value="lasttime">按更新时间</option>
          <option value="id">按数据ID</option>
          <option value="title">按名称</option>
        </select>
        <input type="submit" name="del" value="删除所选" onClick="return test();">
        <font color="#ff0000">注意：未选择则操作无效</font> </td>
    </tr>
    <tr align="center">
      <td class="cmsRow" colspan="9"><table width="95%"  border="0" cellpadding="0" cellspacing="0">
          <tr align="right">
            <td><%showpage "zh",1,"?selectm="&selectm&"&selectkey="&selectkey&"&lrc_select="&lrc_select&"&classid="&request("classid")&"",totalnumber,MaxPerPage,true,true,"首",CurrentPage%></td>
          </tr>
        </table></td>
    </tr>
  </form>
</table>
<%
end sub

sub manage()
dim manage,pagetitle
'id,classid,title,url,lrc,hits,addtime,lasttime,isbest,istop,isdel,sn
dim id,classid,title,url,lrc,hits,addtime,lasttime,isbest,sn
if request("manage")="edit" then
'----------------------------------------------
manage="edit"
pagetitle="修改歌曲"
set rs=conn.execute("select id,classid,title,url,lrc,hits,addtime,lasttime,isbest,sn from cfplay_list where id="&trim(request.QueryString("id"))&" ")
id=rs("id")
classid=rs("classid")
title=rs("title")
url=rs("url")
lrc=rs("lrc")
hits=rs("hits")
addtime=rs("addtime")
lasttime=SystemTime
isbest=rs("isbest")
sn=rs("sn")
rs.close
set rs=nothing
'----------------------------------------------
else
'----------------------------------------------
manage="add"
pagetitle="添加歌曲"
classid=0
title=""
url=""
lrc=""
hits=0
addtime=SystemTime
lasttime=SystemTime
isbest=0
sn=""
'----------------------------------------------
end if
%>
<table border="0" align=center cellpadding="5" cellspacing="1" class="tableBorder">
  <form name="form_cfplay_list_manage" action="?action=save_manage&save_manage=<%=manage%>" method="post">
    <tr>
      <th colspan="2" align="center" ID="TableTitleLink"><%=pagetitle%></th>
    </tr>
    <tr>
      <td align="right" nowrap class="cmsRow01"><strong>所属专辑：</strong></td>
      <td class="cmsRow01"><select name="classid" id="JumpClass">
          <%
sql="select classid,classname from cfplay_class order by sn"
set rs=conn.execute(sql)
	if rs.bof or rs.eof then
		Errmsg=Errmsg&"<li>至少需要一个专辑，请先<a href=""?action=class_manage""><strong>添加</strong></a>！"
		cenfun_error()
		exit sub
	else
		do while not rs.eof
			response.write "<option value="&rs("classid")&""
				if rs("classid")=classid then
					response.write " selected"
				end if
			response.write ">"&rs("classname")&"</option>"			
			rs.movenext
		loop
	end if
rs.close
set rs=nothing
%>
        </select>
        <input type="hidden" value="<%=isbest%>" name="isbest"></td>
    </tr>
    <tr>
      <td align="right" class="cmsRow01"><strong>歌曲名称：</strong></td>
      <td class="cmsRow01"><input name="title" type="text" id="title" value="<%=title%>" size="50" maxlength="45">
        <font color="red">*</font>
        <input type="button" value="检查重复" onClick="checktitle();">
        <%if request("manage")="edit" then%>
        <input name="id" type="hidden" value="<%=id%>">
        <%end if%></td>
    </tr>
    <tr>
      <td align="right" class="cmsRow01"><strong>歌曲地址：</strong></td>
      <td class="cmsRow01"><input name="url" type="text" value="<%=url%>" size="70">
        <font color="red">*</font> 没有可用链接点<a href="http://218.89.108.62/doc" target="_blank">【上传】</a>到共享盘</td>
    </tr>
    <tr>
      <td align="right" class="cmsRow01"><strong>图片地址：</strong></td>
      <td class="cmsRow01"><input name="lrc" id="lrc" type="text" size="70" value="<%=lrc%>"> <font color="red">*</font>
        <input type="button" value="查看" onClick="showurl(document.getElementById('lrc'));">
      </td>
    </tr>
    <tr>
      <td align="right" class="cmsRow01"><strong>序号：</strong></td>
      <td class="cmsRow01"><input name="sn" type="text" size="4" value="<%=sn%>"></td>
    </tr>
    <tr <%if not request("manage")="edit" then%>style="display: none;"<%end if%>>
      <td align="right" class="cmsRow01"><strong>添加时间：</strong></td>
      <td class="cmsRow01"><input name="addtime" id="addtime" type="text" size="20" value="<%=addtime%>">
        <input name="SqlNowString" type="button" onClick="document.getElementById('addtime').value='<%=lasttime%>'" value="更新"/></td>
    </tr>
    <tr <%if not request("manage")="edit" then%>style="display: none;"<%end if%>>
      <td align="right" class="cmsRow01"><strong>更新时间：</strong></td>
      <td class="cmsRow01"><input name="lasttime" type="text" size="20" value="<%=lasttime%>"></td>
    </tr>
    <tr>
      <td colspan="2" align="center" class="cmsRow01"><input type="button" class=button name="submit_cfplay_list_manage" value="<%=pagetitle%>" onClick="return check();">
      </td>
    </tr>
    <tr>
      <td colspan="2" class="cmsRow"><table width="98%" border="0" align="center" cellpadding="0" cellspacing="0">
          <tr>
            <td class="copyright"><span style="font-weight: bold">详细说明：</span><br>
              歌曲名称：必填，建议按照（歌手 - 歌名）的格式填写<br>
              歌曲地址：必填，使用mp3格式地址<br>
              图片地址：必填，建议用外链</td>
          </tr>
        </table></td>
    </tr>
  </form>
</table>
<script LANGUAGE="javascript">
<!--
function showurl(obj){
	if(obj.value!=''){
		var this_url=obj.value;
		var t=this_url.indexOf("http://");
		//alert(t);
		if(t!=-1){
			window.open(this_url,'','status=no,scrollbars=1')
		}else{
			window.open("../"+this_url,'','status=no,scrollbars=1')
		}
	}
}
function checktitle(){
	var this_title=document.getElementById('title').value;
	if(this_title!=''){
		var win='width=400,height=150,left='+(window.screen.width/2-200)+',top='+(window.screen.height/2-100)+',status=no,scrollbars=1';
		window.open('?nomenu=1&action=check_music_name&music_name='+this_title,'',win);
	}
}
function showlrc(){
	var this_title=document.getElementById('title').value;
	if(this_title!=''){
		var win='width=760,height=500,left='+(window.screen.width/2-380)+',top='+(window.screen.height/2-275)+',status=no,scrollbars=1';
		window.open('?nomenu=1&action=make_lrc&lrc_name='+this_title,'lrc_edit',win);
	}
}
function checkspace(checkstr) {
  var str = '';
  for(i = 0; i < checkstr.length; i++) {
    str = str + ' ';
  }
  return (str == checkstr);
}
function check()
{
  if(checkspace(document.form_cfplay_list_manage.title.value)) {
	document.form_cfplay_list_manage.title.focus();
    alert("歌曲名不能为空！");
	return false;
  }
  if (document.form_cfplay_list_manage.url.value=="")
  {
    alert("请填写歌曲地址。");
	document.form_cfplay_list_manage.url.focus();
	return false;
  }
	document.form_cfplay_list_manage.submit();
  }
//-->
</script>
<%
end sub

Sub save_manage()
dim saveaction,sql
dim id,classid,title,url,lrc,hits,addtime,lasttime,isbest,sn
dim addtime_sql,lasttime_sql
	saveaction=request.QueryString("save_manage")
	classid=Request("classid")
		if classid="" then Errmsg=Errmsg&"<li>专辑不能为空！请返回重新填写信息！"
	title=Replace(trim(Request("title")),"'","")
		if title="" then Errmsg=Errmsg&"<li>名称不能为空！请返回重新填写信息！"
	url=Replace(trim(Request("url")),"'","")
		if url="" then Errmsg=Errmsg&"<li>地址不能为空！请返回重新填写信息！"
	lrc=Replace(trim(Request("lrc")),"'","")
	hits=Replace(trim(Request("hits")),"'","")
	addtime=Request("addtime")
		if IsDate(addtime) then
			addtime_sql="addtime='"&addtime&"',"
		end if
	lasttime=Request("lasttime")
		if IsDate(lasttime) then
			lasttime_sql="lasttime='"&lasttime&"',"
		end if
	isbest=Request("isbest")
		if isbest<>1 then isbest=0
	sn=Replace(trim(Request("sn")),"'","")
		if sn="" then sn=0
if saveaction="edit" then
	saveaction=""
	id=Request("id")
	If ErrMsg<>"" Then 
		cenfun_error()
	else
		conn.execute("Update cfplay_list Set classid="&classid&",title='"&title&"',url='"&url&"',lrc='"&lrc&"',isbest="&isbest&","&addtime_sql&""&lasttime_sql&"sn="&sn&" Where id="&id&"")
		SucMsg=SucMsg&"<li>修改资料成功！"
		Cenfun_suc("?")
	end if
end if

if saveaction="add" then
	saveaction=""
	If ErrMsg<>"" Then 
		cenfun_error()
	else
		'response.write "classid="&classid&"/url="&url&"/isbest="&isbest
		sql="insert into cfplay_list (classid,title,url,lrc,addtime,lasttime,isbest,sn) values("&classid&",'"&title&"','"&url&"','"&lrc&"',"&SqlNowString&","&SqlNowString&","&isbest&","&sn&")"
		conn.execute(sql)
		SucMsg=SucMsg&"<li>添加成功！"
		Cenfun_suc("?")
	end if
end if
end sub

sub class_manage()
%>

<script LANGUAGE="javascript">
<!--
function check(){
	if(isNaN(document.form_class_manage_add.sn.value)) {
		document.form_class_manage_add.sn.focus();
		document.form_class_manage_add.reset();
		alert("序号必须位数字");
	}else if(document.form_class_manage_add.sn.value=="") {
		document.form_class_manage_add.sn.focus();
		alert("序号不能为空");
	}else if(document.form_class_manage_add.classname.value=="") {
		document.form_class_manage_add.classname.focus();
		alert("名称不能为空");
	}else{
		document.form_class_manage_add.submit();
	}
}
//-->
</script>
<%
end sub

sub save_class_manage()
dim class_manage
class_manage=request.querystring("class_manage")
if class_manage="del" then
	conn.execute ("delete from cfplay_class where classid="&request.QueryString("classid"))
	SucMsg=SucMsg&"<li>删除成功！"
	'Cenfun_suc("?action=class_manage")
	response.Redirect("?action=class_manage")
else
	dim classname,sn
	classname=request("classname")
		if classname="" then Errmsg=Errmsg&"<li>名称不能为空！请返回重新填写信息！"
	sn=request("sn")
	If ErrMsg<>"" Then 
		cenfun_error()
	elseif class_manage="add" then
		conn.execute("insert into cfplay_class"&"(classname,sn) values"&"('"&classname&"','"&sn&"')")
		SucMsg=SucMsg&"<li>添加成功！"
		Cenfun_suc("?action=class_manage")
	elseif class_manage="edit" then
		sql="update cfplay_class set "
		sql=sql&" classname='"&classname&"',sn="&sn&" where classid="&request.QueryString("classid")
		conn.execute(sql)
		SucMsg=SucMsg&"<li>修改成功！"
		'Cenfun_suc("?action=class_manage")
		response.Redirect("?action=class_manage")
	end if
end if
end sub

sub config()
sql="select cflist,readme,cfversion,copyright from cfplay_config"
set rs=conn.execute(sql)
if not rs.eof then
%>

<script LANGUAGE="javascript">
<!--
function checkspace(checkstr) {
  var str = '';
  for(i = 0; i < checkstr.length; i++) {
    str = str + ' ';
  }
  return (str == checkstr);
}
function check_config()
{
  if(checkspace(document.form_config.cflist.value)) {
	document.form_config.cflist.focus();
    alert("歌曲列表不能为空！");
	return false;
  }
	document.form_config.submit();
  }
//-->
</script>
<%
end if
rs.close
set rs=nothing
end sub

sub save_config()
dim cflist,readme,cfversion,copyright
	cflist=request("cflist")
		if cflist="" then Errmsg=Errmsg&"<li>播放列表不能为空！请返回重新填写信息！"
	readme=Request("readme")		
	cfversion=Request("cfversion")
	copyright=Request("copyright")	
	readme=AlvinReplaceStr(readme)
	If ErrMsg<>"" Then 
		cenfun_error()
	else
			conn.execute("update cfplay_config set cflist='"&cflist&"',readme="""&readme&""",cfversion='"&cfversion&"',copyright='"&copyright&"'")
		SucMsg=SucMsg&"<li>修改资料成功！"
		Cenfun_suc("?action=config")
	end if
end sub

Function AlvinReplaceStr(Byval Str)	'替换干扰特殊实体"&"和"<"
	Str = Replace(Str, "&", "&amp;")
	Str = Replace(Str, "</a>", "&lt;/a&gt;")	
	Str = Replace(Str, ">", "&gt;")	
	Str = Replace(Str, "line&gt;", "line>")
	AlvinReplaceStr = Replace(Str, "<a href", "&lt;a href")
End Function

sub make_xml()
%>
<table border="0" cellspacing="1" cellpadding="5" align="center" class="tableBorder">
  <tr>
    <th colspan="4" align="center" id="TableTitleLink">生成列表文件</th>
  </tr>
  <tr>
    <td align="right" class="cmsRow">注意：</td>
    <td class="cmsRow">所有的操作完成，最后请务必在这里生成列表文件方能更新列表！</td>
  </tr>
  <tr>
    <td align="right" nowrap="nowrap" class="cmsRow">生成歌曲列表文件：</td>
    <td class="cmsRow"><input type="button" onClick="document.location='?action=make_xml&make_xml=make_list'" class="button" name="submit_config2" value=" 生 成 " /></td>
  </tr>
  <%if request("make_xml")="make_list" then%>
  <tr>
    <td align="right" nowrap="nowrap" class="cmsRow">　</td>
    <td class="cmsRow"><%
dim rsclass,num
num=0
dim cflist_str,cflist_save_str,file_server,file_path,file_name
file_server="../"
file_path="../"
file_name="list"
dim xml_head,xml_foot
xml_head="var t = {playlist:["
xml_foot="],autoPlay:true};$('.jAudio--player').jAudio(t);"

'#######################################################
set rsclass=conn.execute("select classid,classname from cfplay_class order by sn")
do while not rsclass.eof
	cflist_str=xml_head
	set rs=conn.execute("select title,url,lrc from cfplay_list where classid="&rsclass("classid")&" order by sn")
	do while not rs.eof	
		cflist_str=cflist_str&make_cflist_music(rs("title"),rs("url"),rs("lrc"))
	rs.movenext
	loop
	rs.close
	set rs=nothing
	cflist_str=cflist_str&xml_foot
	make_file cflist_str,file_path&file_name&num&".js"
	cflist_save_str=cflist_save_str&Chr(13) & Chr(10)&"<list name="""&rsclass("classname")&""""
	cflist_save_str=cflist_save_str&">"&file_server&file_name&num&".js</list>"
	response.write "生成 <a href='"&file_path&file_name&num&".js' target='_blank' style='color:#ff0000;'>"&file_path&file_name&num&".js</a><br>"
num=num+1
rsclass.movenext
loop
conn.execute("update cfplay_config set cflist='"&cflist_save_str&"'")
rsclass.close
set rsclass=nothing
%>
    </td>
  </tr>
  <%end if%>

</table>
<%
end sub

function make_file(str,path)
    dim fs,fsowrite
	on error resume next
	Set fs=CreateObject("Scripting.fileSystemObject")
    	Set fsowrite = fs.CreateTextFile(server.MapPath(path),true)
        fsowrite.Write str
        fsowrite.close
		set fsowrite=nothing
	set fs=nothing
	if err.number<>0 then
		response.write "失败,"&Err.Description&"，您的空间不支持FSO，请同您的空间商联系，或者查看相关权限设置"
	else 
		response.write "成功"
	end if
end function

function make_cflist_music(title,url,lrc)
	dim str
		str=str&"{"
			str=str&"file:'"&url&"',"
			str=str&"thumb:'"&lrc&"',"
			str=str&"trackName:'"&title&"'"
		str=str&"},"
	make_cflist_music=str
end function

sub check_music_name()
%>
<table border="0" cellspacing="2" cellpadding="5" align="center" width="95%">
  <tr>
    <td align="center"><%
	set rs=conn.execute("select title from cfplay_list Where title='"&request("music_name")&"'")
	if rs.eof then
		response.Write("可以添加！")
	else
		response.Write("已经存在<a href=""javascript:search_music_name('"&request("music_name")&"')""><font color=#ff0000>"&rs("title")&"</font></a>")
	end if
	rs.close
	set rs=nothing
%>
    </td>
  </tr>
  <tr>
    <td align="center"><input type="button" value="关 闭" onClick="window.close();" /></td>
  </tr>
</table>
<script language="JavaScript" type="text/javascript">
function search_music_name(music_name){
	opener.location="?selectkey="+music_name;
	window.close();
}
</script>


<%
end sub
%>