<%
'聊天室配置
dim admins:         admins="ch3"                               '管理员用户,可自行配置,每个管理员以英文逗号(,)分割
dim pwd:            pwd="43894a0e21232f297a57a5a743894a0e4a801fc3"      '管理密码,所有管理员使用一个密码!本密码经MD5加密,默认为admin
dim adminToFront:   adminToFront=true                                  '管理员登录后是否显示到前台(注意,如果选择true,则登录后台的同时登录前台,前台无需再用另一账号),建议设置为false
dim msgExpires:     msgExpires=4320                                   '信息过期时间,以分钟为单位
dim userExpires:    userExpires=12                                      '用户过期时间,以分钟为单位
dim howToShowMsg:	howToShowMsg=false									'信息的显示方式，默认为false，则显示最近20条记录，设为true，只显示用户进入网页后的信息
'结束配置

dim conn,rs,connstr,sql,dtsDT
dtsDT=cdate("2000-1-1 0:00:00")
set conn=server.createobject("adodb.connection")
connstr="provider=microsoft.jet.oledb.4.0;data source=" & server.mappath("data/data.asp")
err.clear
conn.open(connstr)
if err then
	set conn=nothing
	response.write "数据库连接错误!"
	response.end
end if

function isOnline(byval usern)
    sql="select * from [online] where [User]='" & usern & "'"
    set tempRs=server.CreateObject("adodb.recordset")
    tempRs.Open sql,conn,1,1
    if tempRs.EOF and temprs.BOF then
        isOnline=false
    else
        isOnline=true
    end if
    temprs.Close
    set temprs=nothing
end function

'===========================
'函数名:DTS
'作  用:获取时间戳
'===========================
Public Function DTS(byval dt)
    DTS=clng(datediff("s",dtsDT,dt))
end function

'===========================
'函数名:DT
'作  用:获取时间
'===========================
Public Function DT(byval dts)
    DT=dateAdd("s",dts,dtsDT)
end function

%>