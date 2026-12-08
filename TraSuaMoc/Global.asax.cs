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
