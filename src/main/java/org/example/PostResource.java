package org.example;

import jakarta.inject.Inject;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import org.eclipse.microprofile.rest.client.inject.RestClient;

import java.util.List;

@Path("/api/posts")
public class PostResource {

    @Inject
    @RestClient
    PostClient postClient;

    @GET
    public List<Post> getAllPosts() {
        return postClient.getAll();
    }

    @GET
    @Path("/{id}")
    public Post getPost(@PathParam("id") Long id) {
        return postClient.getById(id);
    }

    @POST
    public Post createPost(Post post) {
        return postClient.create(post);
    }
}
