<%@ Language=VBScript %>
<%response.charset="utf-8"%>
<!--#include file="inc/conn.asp"-->
<!--#include file="inc/pages.asp"-->
<%
if trim(request.form("rnd"))="" then
    response.write "非法提交!"
    response.end
end if
%>

<%
if trim(session("intime"))="" then session("intime")=DTS(now())
sql="select Top 30 * from [Msg] order by [ID] DESC"
if howToShowMsg then sql="select Top 30 * from [Msg] where ([MsgDate] -" & session("intime") & " >0) order by [ID] DESC"
set rs=server.createobject("adodb.recordset")
rs.open sql,conn,1,1
if rs.eof and rs.bof then
    response.write ""
else
    dim k:k=0
    dim str:str=""
    dim dels:dels=""
    do while not rs.eof
        k=k+1
        
        ' ========== 修复：在循环开始时重置dels ==========
        dels = "" ' 每次循环都重置dels
        
        ' ========== 修复：先判断管理员权限并设置dels ==========
        if session("admin")<>"" then
            dels="<a href=""#"" onclick=""delMsg(" & rs("ID") & ");"">删除信息</a>"
        end if
        
        ' ========== 修复：正确的HTML结构 ==========
        dim currentStr:currentStr = ""
        
        ' 构建当前消息的HTML
        currentStr = "<div class=""nr"">"
        currentStr = currentStr & "<b>" & rs("FromUser") & "</b>"
        currentStr = currentStr & "<span> @ </span>"
        currentStr = currentStr & "<b style=""color:#6fb4e6;"">" & rs("ToUser") & "</b>"
        currentStr = currentStr & "<br />"
        
        ' 处理内容
        content = rs("MsgContent")
        content = replace(replace(content,"<","&lt;"),">","&gt;")
        currentStr = currentStr & "<span style='color:" & rs("MsgColor") & "'>" & content & "</span>"
        
        ' 添加表情
        if rs("MsgFace")<>"" then
            currentStr = currentStr & "<img src=""" & rs("MsgFace") & """ />"
        end if
        
        ' 添加时间和删除链接
        currentStr = currentStr & "<br><span class=""xiao"">" & dt(rs("MsgDate")) & " " & dels & "</span>"
        currentStr = currentStr & "</div><br>"
        
        ' 将当前消息添加到总字符串前面（最新的在最前面）
        str = currentStr & str
        
        rs.movenext
    loop
end if

rs.close
set rs=nothing
conn.close
set conn=nothing
response.write str
%>
