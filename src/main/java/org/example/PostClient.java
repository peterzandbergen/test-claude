package org.example;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import org.eclipse.microprofile.rest.client.inject.RegisterRestClient;

import java.util.List;

@Path("/posts")
@RegisterRestClient(configKey = "posts-api")
public interface PostClient {

    @GET
    List<Post> getAll();

    @GET
    @Path("/{id}")
    Post getById(@PathParam("id") Long id);

    @POST
    Post create(Post post);
}
