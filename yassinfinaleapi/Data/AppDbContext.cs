using Microsoft.EntityFrameworkCore;
using yassinfinaleapi.Cadeaux.Data;
using yassinfinaleapi.Users.Data;

namespace yassinfinaleapi.Data
{
	public class AppDbContext : DbContext
	{
		public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
		{
		}

		public DbSet<User> Users { get; set; }
		public DbSet<Cadeau> Cadeaux { get; set; }
		public DbSet<UserCadeau> UserCadeaux { get; set; }

		protected override void OnModelCreating(ModelBuilder modelBuilder)
		{
			base.OnModelCreating(modelBuilder);

			modelBuilder.Entity<User>(entity =>
			{
				entity.HasKey(u => u.Id);
				entity.Property(u => u.Email).IsRequired();
				entity.HasIndex(u => u.Email).IsUnique();
			});

			modelBuilder.Entity<Cadeau>(entity =>
			{
				entity.HasKey(c => c.Id);
			});

			modelBuilder.Entity<UserCadeau>(entity =>
			{
				entity.HasKey(uc => uc.Id);
				entity.HasOne(uc => uc.User)
					.WithMany()
					.HasForeignKey(uc => uc.UserId)
					.OnDelete(DeleteBehavior.Cascade);

				entity.HasOne(uc => uc.Cadeau)
					.WithMany()
					.HasForeignKey(uc => uc.CadeauId)
					.OnDelete(DeleteBehavior.Cascade);
			});
		}
	}
} 