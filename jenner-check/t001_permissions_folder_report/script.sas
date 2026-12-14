/* Sample stand-ins for the REST responses (fullperm, resp.items); the steps below are from Permissions.sas */
libname resp "%sysfunc(pathname(work))";
data resp.items;
  length id $36 name $40 description $60 createdby modifiedby $20;
  ordinal_items=1; id='a1'; name='Public'; description='Shared'; createdby='admin'; modifiedby='admin'; creationtimestamp='2024-01-01T00:00:00Z'; modifiedtimestamp='2024-02-01T00:00:00Z'; output;
  ordinal_items=2; id='b2'; name='Reports'; description='Reports'; createdby='sas'; modifiedby='sas'; creationtimestamp='2024-01-05T00:00:00Z'; modifiedtimestamp='2024-02-05T00:00:00Z'; output;
run;
data fullperm;
  length folderURI $80 ordinal_principal 8 version 8 type $32 name $32 create delete remove secure update add read $12;
  folderURI='/folders/folders/a1'; ordinal_principal=1; version=1; type='user'; name='alice'; create='permit'; delete='deny'; remove='deny'; secure='deny'; update='permit'; add='permit'; read='permit'; output;
  folderURI='/folders/folders/b2'; ordinal_principal=1; version=1; type='group'; name='analysts'; create='deny'; delete='deny'; remove='deny'; secure='deny'; update='deny'; add='deny'; read='permit'; output;
run;

data subid;
	set fullperm;
	id = scan(folderURI, 3, '/');
run;
		
proc sql;
	create table left_sql as
	select a.*,	b.name as labeled, b.ordinal_items, b.description, b.createdby, b.modifiedby, b.creationtimestamp, b.modifiedtimestamp
		from subid a
			left join
				resp.items b
				on a.id = b.id
			order by ordinal_items, ordinal_principal;
quit;
proc print data=left_sql; run;
