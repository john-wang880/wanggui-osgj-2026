extends RefCounted
# Only the main thread schedules writes. One immutable snapshot at a time touches the files.
var path:String
var temp_suffix:=".%d.%d.tmp"%[OS.get_process_id(),get_instance_id()]
var pending:Dictionary={}
var task_id:=-1
var write_error:Error=OK
var preserve_backup:=false

func submit(snapshot:Dictionary)->void:
	pending=snapshot
	if task_id==-1:start_next()

func start_next()->void:
	var snapshot:=pending
	pending={}
	task_id=WorkerThreadPool.add_task(write.bind(snapshot,preserve_backup))

func poll(wait:=false)->Error:
	var status:Error=OK
	while task_id!=-1 and (wait or WorkerThreadPool.is_task_completed(task_id)):
		WorkerThreadPool.wait_for_task_completion(task_id)
		task_id=-1
		if write_error==OK:preserve_backup=false
		else:status=write_error
		if not pending.is_empty():start_next()
	return status

func write(snapshot:Dictionary,keep_backup:bool)->void:
	var cfg:=ConfigFile.new()
	cfg.set_value("episode","data",snapshot.data)
	cfg.set_value("episode","muted",snapshot.muted)
	var temporary:=path+temp_suffix
	var backup_temporary:=path+".bak"+temp_suffix
	write_error=cfg.save(temporary)
	if write_error!=OK:return
	if not keep_backup and FileAccess.file_exists(path):
		write_error=DirAccess.copy_absolute(path,backup_temporary)
		if write_error==OK:write_error=DirAccess.rename_absolute(backup_temporary,path+".bak")
		if write_error!=OK:return
	write_error=DirAccess.rename_absolute(temporary,path)

