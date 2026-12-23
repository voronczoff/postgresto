--liquibase formatted sql
--changeset postgresto:docs_mandatory_triggers runOnChange:true runInTransaction:true splitStatements:true logicalFilePath:schema/cumulative_changelog.xml

DROP TRIGGER IF EXISTS update_timestamp_config ON postgresto.config;
CREATE TRIGGER update_timestamp_config
  BEFORE UPDATE ON postgresto.config
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.update_timestamp();

DROP TRIGGER IF EXISTS update_timestamp_menu ON postgresto.menu;
CREATE TRIGGER update_timestamp_menu
  BEFORE UPDATE ON postgresto.menu
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.update_timestamp();

DROP TRIGGER IF EXISTS update_timestamp_view ON postgresto.view;
CREATE TRIGGER update_timestamp_view
  BEFORE UPDATE ON postgresto.view
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.update_timestamp();

DROP TRIGGER IF EXISTS update_timestamp_systeminfo ON postgresto.systeminfo;
CREATE TRIGGER update_timestamp_systeminfo
  BEFORE UPDATE ON postgresto.systeminfo
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.update_timestamp();

DROP TRIGGER IF EXISTS update_timestamp_serverinfo ON postgresto.serverinfo;
CREATE TRIGGER update_timestamp_serverinfo
  BEFORE UPDATE ON postgresto.serverinfo
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.update_timestamp();

DROP TRIGGER IF EXISTS set_audit_user_config ON postgresto.config;
CREATE TRIGGER set_audit_user_config
  BEFORE INSERT OR UPDATE ON postgresto.config
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.set_audit_user();

DROP TRIGGER IF EXISTS set_audit_user_menu ON postgresto.menu;
CREATE TRIGGER set_audit_user_menu
  BEFORE INSERT OR UPDATE ON postgresto.menu
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.set_audit_user();

DROP TRIGGER IF EXISTS set_audit_user_view ON postgresto.view;
CREATE TRIGGER set_audit_user_view
  BEFORE INSERT OR UPDATE ON postgresto.view
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.set_audit_user();

DROP TRIGGER IF EXISTS config_trg_log_history ON postgresto.config;
CREATE TRIGGER config_trg_log_history
  AFTER INSERT OR UPDATE OR DELETE ON postgresto.config
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.history_log_changes();

DROP TRIGGER IF EXISTS menu_trg_log_history ON postgresto.menu;
CREATE TRIGGER menu_trg_log_history
  AFTER INSERT OR UPDATE OR DELETE ON postgresto.menu
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.history_log_changes();

DROP TRIGGER IF EXISTS view_trg_log_history ON postgresto.view;
CREATE TRIGGER view_trg_log_history
  AFTER INSERT OR UPDATE OR DELETE ON postgresto.view
  FOR EACH ROW
  EXECUTE FUNCTION postgresto.history_log_changes();

NOTIFY pgrst, 'reload schema';
