using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using yassinfinaleapi.Users.Repo;
using yassinfinaleapi.Users.Services;
using yassinfinaleapi.Cadeaux.Repo;
using yassinfinaleapi.Cadeaux.Services;
using Microsoft.EntityFrameworkCore;
using yassinfinaleapi.Data;

namespace yassinfinaleapi
{
    public class Startup
    {
        public Startup(IConfiguration configuration)
        {
            Configuration = configuration;
        }

        public IConfiguration Configuration { get; }

        // This method gets called by the runtime. Use this method to add services to the container.
        public void ConfigureServices(IServiceCollection services)
        {
            services.AddRazorPages();
            services.AddControllers(); // Add support for API controllers
            
            // Add CORS services
            services.AddCors(options =>
            {
                options.AddPolicy("AllowAll",
                    builder =>
                    {
                        builder.AllowAnyOrigin()
                               .AllowAnyMethod()
                               .AllowAnyHeader();
                    });
            });
            
            // Register EF Core DbContext (SQL Server)
            services.AddDbContext<AppDbContext>(options =>
                options.UseSqlServer(Configuration.GetConnectionString("DefaultConnection")));
            
            // Register repositories (scoped to match DbContext lifetime)
            services.AddScoped<IUserRepository, UserRepository>();
            services.AddScoped<ICadeauRepository, CadeauRepository>();
            
            // Register services
            services.AddScoped<ICadeauService, CadeauService>();
            services.AddScoped<IUserService, UserService>();
        }

        // This method gets called by the runtime. Use this method to configure the HTTP request pipeline.
        public void Configure(IApplicationBuilder app, IWebHostEnvironment env)
        {
            if (env.IsDevelopment())
            {
                app.UseDeveloperExceptionPage();
            }
            else
            {
                app.UseExceptionHandler("/Error");
                // The default HSTS value is 30 days. You may want to change this for production scenarios, see https://aka.ms/aspnetcore-hsts.
                app.UseHsts();
                app.UseHttpsRedirection(); // Only redirect to HTTPS in production
            }

            // CORS must be applied FIRST — before routing, auth, and static files
            // so that browsers always receive CORS headers, even on error responses.
            app.UseCors("AllowAll");

            app.UseStaticFiles();
            app.UseRouting();
            app.UseAuthorization();

            app.UseEndpoints(endpoints =>
            {
                endpoints.MapRazorPages();
                endpoints.MapControllers(); // Map controller routes
            });
        }
    }
}