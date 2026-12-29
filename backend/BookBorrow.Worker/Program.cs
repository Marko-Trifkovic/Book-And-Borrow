using BookBorrow.Worker;
using EasyNetQ;

DotNetEnv.Env.TraversePath().Load();

HostApplicationBuilder builder = Host.CreateApplicationBuilder(args);

builder.Services.AddEasyNetQ($"host={builder.Configuration["RABBITMQ_HOST"] ?? "localhost"};username={builder.Configuration["RABBITMQ_USER"]};password={builder.Configuration["RABBITMQ_PASSWORD"]}")
    .UseSystemTextJson();
builder.Services.AddHostedService<EmailConsumer>();

builder.Build().Run();
