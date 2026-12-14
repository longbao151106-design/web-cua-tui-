using System.Configuration;
using System.Web;
using System.Web.Mvc;
using System.Web.Routing;
using System.Data.Entity;
using TraSuaMoc.Data;

namespace TraSuaMoc
{
    public class MvcApplication : HttpApplication
    {
        protected void Application_Error()
        {
            if (!(Server.GetLastError()?.GetBaseException() is LocalTeaDatabaseUnavailableException))
                return;

            Server.ClearError();
            Response.Clear();
            Response.StatusCode = 503;
            Response.TrySkipIisCustomErrors = true;
            Response.ContentType = "text/plain; charset=utf-8";
            Response.Write("Mộc Trà Sữa chưa mở được cơ sở dữ liệu 2400003600. " +
                "Kiểm tra SQL Server Express hoặc LocalDB đang chạy và tài khoản Windows có quyền sử dụng database. " +
                "Mở tệp database/2400003600.sql trong SSMS và chạy để cài đặt cơ sở dữ liệu.");
        }

        protected void Application_Start()
        {
            MvcHandler.DisableMvcResponseHeader = true;
            if (string.Equals(ConfigurationManager.AppSettings["DatabaseProvisionedBySql"], "true", System.StringComparison.OrdinalIgnoreCase))
                Database.SetInitializer<TeaContext>(null);
            else
                Database.SetInitializer(new TeaInitializer());
            GlobalFilters.Filters.Add(new HandleErrorAttribute());
            RouteTable.Routes.IgnoreRoute("{resource}.axd/{*pathInfo}");
            RouteTable.Routes.MapRoute("Default", "{controller}/{action}/{id}", new { controller = "Home", action = "Index", id = UrlParameter.Optional });
        }
    }
}
